package com.ensembleui.network_engine;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Base64;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.nio.ByteBuffer;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.Executors;
import org.chromium.net.CronetEngine;
import org.chromium.net.CronetException;
import org.chromium.net.CronetProvider;
import org.chromium.net.RequestFinishedInfo;
import org.chromium.net.UploadDataProviders;
import org.chromium.net.UrlRequest;
import org.chromium.net.UrlResponseInfo;

/** Streams Cronet responses on Dart demand and configures native public-key pins. */
public final class NetworkEnginePlugin implements FlutterPlugin {
    private final Handler main = new Handler(Looper.getMainLooper());
    private final Map<String, CronetEngine> engines = new HashMap<>();
    private final Map<String, Transfer> requests = new HashMap<>();
    private final ScheduledExecutorService worker = Executors.newSingleThreadScheduledExecutor();
    private MethodChannel channel;
    private Context context;

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "com.ensembleui.network_engine/cronet");
        channel.setMethodCallHandler((call, result) -> worker.execute(() -> handle(call, result)));
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        worker.execute(() -> {
            for (Transfer transfer : requests.values()) transfer.cancel();
            requests.clear();
            for (CronetEngine engine : engines.values()) shutdown(engine, 0);
            engines.clear();
            worker.shutdown();
        });
    }

    private void handle(MethodCall call, MethodChannel.Result reply) {
        try {
            String owner = call.argument("owner");
            String id = call.argument("id");
            switch (call.method) {
                case "open":
                    CronetEngine engine = engines.get(owner);
                    if (engine == null) {
                        try {
                            engine = createEngine(call.argument("pins"));
                        } catch (Exception | LinkageError unavailable) {
                            reply.error("cronet-unavailable", "Native Cronet is unavailable.", null);
                            return;
                        }
                        engines.put(owner, engine);
                    }
                    start(engine, call, owner, id, reply);
                    break;
                case "read":
                    Transfer transfer = requests.get(id);
                    if (transfer == null) succeed(reply, null);
                    else transfer.read(reply);
                    break;
                case "cancel":
                    Transfer cancelled = requests.remove(id);
                    if (cancelled != null) cancelled.cancel();
                    succeed(reply, null);
                    break;
                case "close":
                    requests.values().removeIf(active -> {
                        if (!active.owner.equals(owner)) return false;
                        active.cancel();
                        return true;
                    });
                    CronetEngine closed = engines.remove(owner);
                    if (closed != null) shutdown(closed, 0);
                    succeed(reply, null);
                    break;
                default:
                    reply.notImplemented();
            }
        } catch (Exception | LinkageError error) {
            fail(reply, "Cronet could not enforce the request policy.");
        }
    }

    private CronetEngine createEngine(Map<String, List<String>> pins) {
        CronetProvider provider = CronetProvider.getAllProviders(context).stream()
            .filter(candidate -> candidate.isEnabled()
                && !CronetProvider.PROVIDER_NAME_FALLBACK.equals(candidate.getName()))
            .min(Comparator.comparing(candidate ->
                CronetProvider.PROVIDER_NAME_APP_PACKAGED.equals(candidate.getName()) ? 0 : 1))
            .orElseThrow(() -> new IllegalStateException("Native Cronet is unavailable"));
        CronetEngine.Builder builder = provider.createBuilder()
            .enableHttp2(true)
            .enableQuic(true)
            .enableHttpCache(CronetEngine.Builder.HTTP_CACHE_DISABLED, 0);
        if (!pins.isEmpty()) builder.enablePublicKeyPinningBypassForLocalTrustAnchors(false);
        for (Map.Entry<String, List<String>> entry : pins.entrySet()) {
            Set<byte[]> hashes = new HashSet<>();
            for (String hash : entry.getValue()) hashes.add(Base64.decode(hash, Base64.DEFAULT));
            builder.addPublicKeyPins(entry.getKey(), hashes, false, new Date(253402300799000L));
        }
        return builder.build();
    }

    private void start(CronetEngine engine, MethodCall call, String owner, String id,
                       MethodChannel.Result reply) {
        boolean collectMetrics = Boolean.TRUE.equals(call.argument("metrics"));
        Transfer transfer = new Transfer(owner, id, reply, collectMetrics);
        UrlRequest.Builder builder = engine.newUrlRequestBuilder(call.argument("url"), transfer, worker);
        builder.setHttpMethod(call.argument("method"));
        if (collectMetrics) {
            builder.setRequestFinishedListener(new RequestFinishedInfo.Listener(worker) {
                @Override
                public void onRequestFinished(RequestFinishedInfo info) {
                    transfer.recordMetrics(info.getMetrics());
                }
            });
        }
        Integer priority = call.argument("priority");
        if (priority != null) builder.setPriority(4 - priority);
        Map<String, String> headers = call.argument("headers");
        for (Map.Entry<String, String> header : headers.entrySet()) {
            builder.addHeader(header.getKey(), header.getValue());
        }
        byte[] body = call.argument("body");
        if (body != null && body.length > 0) {
            if (!headers.containsKey("content-type")) builder.addHeader("Content-Type", "application/octet-stream");
            builder.setUploadDataProvider(UploadDataProviders.create(body), worker);
        }
        transfer.request = builder.build();
        requests.put(id, transfer);
        try {
            transfer.request.start();
        } catch (RuntimeException error) {
            requests.remove(id);
            throw error;
        }
    }

    private void shutdown(CronetEngine engine, int retries) {
        try {
            engine.shutdown();
        } catch (IllegalStateException active) {
            if (retries < 20) main.postDelayed(() -> shutdown(engine, retries + 1), 50);
        }
    }

    private void succeed(MethodChannel.Result reply, Object result) {
        // MethodChannel.Result can reply directly from the Cronet worker.
        if (reply != null) reply.success(result);
    }

    private void fail(MethodChannel.Result reply, String message) {
        if (reply != null) reply.error("cronet-request", message, null);
    }

    private final class Transfer extends UrlRequest.Callback {
        final String owner;
        final String id;
        final ByteBuffer buffer = ByteBuffer.allocateDirect(64 * 1024);
        UrlRequest request;
        MethodChannel.Result headersReply;
        MethodChannel.Result bodyReply;
        Map<String, Object> metrics;
        boolean succeeded;
        final boolean collectMetrics;

        Transfer(String owner, String id, MethodChannel.Result reply, boolean collectMetrics) {
            this.owner = owner;
            this.id = id;
            headersReply = reply;
            this.collectMetrics = collectMetrics;
        }

        private Map<String, Object> headers(UrlResponseInfo info, boolean redirect) {
            Map<String, String> headers = new HashMap<>();
            for (Map.Entry<String, List<String>> header : info.getAllHeaders().entrySet()) {
                headers.put(header.getKey().toLowerCase(Locale.ROOT), String.join(",", header.getValue()));
            }
            Map<String, Object> response = new HashMap<>();
            response.put("headers", headers);
            response.put("status", info.getHttpStatusCode());
            response.put("reason", info.getHttpStatusText());
            response.put("protocol", info.getNegotiatedProtocol());
            response.put("redirect", redirect);
            return response;
        }

        void read(MethodChannel.Result reply) {
            if (bodyReply != null) {
                fail(reply, "A response read is already pending.");
                return;
            }
            bodyReply = reply;
            buffer.clear();
            request.read(buffer);
        }

        void cancel() {
            fail(headersReply, "Request cancelled.");
            headersReply = null;
            fail(bodyReply, "Request cancelled.");
            bodyReply = null;
            request.cancel();
        }

        @Override
        public void onRedirectReceived(UrlRequest request, UrlResponseInfo info, String target) {
            succeed(headersReply, headers(info, true));
            headersReply = null;
            requests.remove(id);
            request.cancel();
        }

        @Override
        public void onResponseStarted(UrlRequest request, UrlResponseInfo info) {
            succeed(headersReply, headers(info, false));
            headersReply = null;
        }

        @Override
        public void onReadCompleted(UrlRequest request, UrlResponseInfo info, ByteBuffer data) {
            data.flip();
            byte[] chunk = new byte[data.remaining()];
            data.get(chunk);
            succeed(bodyReply, chunk);
            bodyReply = null;
        }

        private void recordMetrics(RequestFinishedInfo.Metrics nativeMetrics) {
            metrics = new HashMap<>();
            metrics.put("reused", nativeMetrics.getSocketReused());
            duration("dns", nativeMetrics.getDnsStart(), nativeMetrics.getDnsEnd());
            duration("tcp", nativeMetrics.getConnectStart(), nativeMetrics.getConnectEnd());
            duration("tls", nativeMetrics.getSslStart(), nativeMetrics.getSslEnd());
            if (succeeded) finishBody();
        }

        private void duration(String key, Date start, Date end) {
            if (start != null && end != null && end.getTime() >= start.getTime()) {
                metrics.put(key, end.getTime() - start.getTime());
            }
        }

        private void finishBody() {
            succeed(bodyReply, metrics);
            bodyReply = null;
            requests.remove(id);
        }

        @Override
        public void onSucceeded(UrlRequest request, UrlResponseInfo info) {
            succeeded = true;
            if (!collectMetrics || metrics != null) finishBody();
            else worker.schedule(this::finishBody, 100, TimeUnit.MILLISECONDS);
        }

        @Override
        public void onFailed(UrlRequest request, UrlResponseInfo info, CronetException error) {
            fail(headersReply, "Cronet request failed.");
            fail(bodyReply, "Cronet response failed.");
            requests.remove(id);
        }

        @Override
        public void onCanceled(UrlRequest request, UrlResponseInfo info) {
            requests.remove(id);
        }
    }
}
