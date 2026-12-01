import 'dart:async';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'platform.dart' as platform;

/// An adapter family for explicit client and benchmark configuration.
enum PlatformTransport { automatic, dartIo, urlSession, cronet, fetch }

/// Creates a platform adapter. Automatic selection matches a default engine.
///
/// Low-level callers own the adapter and must enforce their own request
/// lifecycle and redirect policy. Prefer NetworkEngine for application use.
/// Disable [collectTransportMetrics] to benchmark the Cronet path that skips
/// waiting for optional connection metrics. Protocol remains available.
NetworkTransport createPlatformTransport({
  PlatformTransport kind = PlatformTransport.automatic,
  bool collectTransportMetrics = true,
}) => platform.createTransport(kind, collectTransportMetrics);

/// Features a transport can promise before a request is sent.
class TransportCapabilities {
  const TransportCapabilities({
    this.streamingUpload = false,
    this.manualRedirects = true,
    this.publicKeyPinning = false,
    this.ambientCredentials = false,
    this.protocols = const {'http/1.1'},
  });
  final bool streamingUpload,
      manualRedirects,
      publicKeyPinning,
      ambientCredentials;
  final Set<String> protocols;
}

/// Reports startup failure before any request bytes were sent.
class TransportUnavailable implements Exception {
  const TransportUnavailable();
}

/// A reusable adapter. When manual redirects are advertised, [send] must return
/// a redirect response without following it. Abort signals complete normally.
abstract interface class NetworkTransport {
  String get name;
  TransportCapabilities get capabilities;
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  );
  Future<void> close();
}

/// Adapter for package:http clients.
class HttpTransport implements NetworkTransport {
  HttpTransport(
    this.client, {
    required this.name,
    required this.capabilities,
    this.protocolOf,
    this.metricsOf,
    this.onClose,
  });

  final http.Client client;
  @override
  final String name;
  @override
  final TransportCapabilities capabilities;
  final String? Function(http.StreamedResponse)? protocolOf;
  final NetworkStreamResponse Function(http.BaseRequest, NetworkStreamResponse)?
  metricsOf;
  final Future<void> Function()? onClose;

  @override
  Future<NetworkStreamResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    final outgoing = _OutgoingRequest(request, abort);
    final response = await client.send(outgoing);
    final result = NetworkStreamResponse(
      statusCode: response.statusCode,
      stream: response.stream,
      headers: Map.unmodifiable(response.headers),
      contentLength: response.contentLength,
      reasonPhrase: response.reasonPhrase,
      protocol: protocolOf?.call(response),
      url: response is http.BaseResponseWithUrl
          ? (response as http.BaseResponseWithUrl).url
          : request.uri,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
    );
    return metricsOf?.call(outgoing, result) ?? result;
  }

  @override
  Future<void> close() async {
    final close = onClose;
    if (close != null) {
      await close();
    } else {
      client.close();
    }
  }
}

class _OutgoingRequest extends http.BaseRequest implements http.Abortable {
  _OutgoingRequest(this.source, this.abortTrigger)
    : super(source.method, source.uri) {
    headers.addAll(source.headers);
    contentLength = source.body == null
        ? (headers.containsKey('content-length') ? null : 0)
        : source.body?.length;
    followRedirects = source.followRedirects;
    maxRedirects = source.maxRedirects;
    persistentConnection = source.persistentConnection;
  }

  final NetworkRequest source;
  @override
  final Future<void> abortTrigger;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(source.body?.open() ?? const Stream.empty());
  }
}
