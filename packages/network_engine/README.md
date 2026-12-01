# Network Engine

A Flutter networking engine with platform HTTP clients, request scheduling,
opt-in caching and retries, streaming transfers, and real-time connections.

## Quick start

```dart
import 'package:network_engine/network_engine.dart';

Future<void> load(Uri endpoint) async {
  final engine = NetworkEngine();
  try {
    final response = await engine.get(
      endpoint.toString(),
      options: const RequestOptions(
        priority: RequestPriority.high,
        deduplicate: true,
        timeout: Duration(seconds: 10),
        cache: CachePolicy(ttl: Duration(minutes: 1)),
      ),
    );
    print(response.statusCode);
  } finally {
    await engine.close();
  }
}
```

Keep an engine for the lifetime of a service to reuse connections. Pass
`engine.client` to libraries that accept an `http.Client`. A library that closes
that client also initiates engine shutdown. For a streamed response, consume
its body or call `await response.cancel?.call()`.

HTTP errors are returned as status codes. Use `NetworkFailure.kind` for engine
errors. For an upload source, use a single-subscription stream. Represent bodies
as bytes when replay is needed. Buffered reads have a default 16 MiB
response limit. Use `send()` or `download()` for larger responses.

## Platforms

Flutter 3.47.2 and Dart 3.13.2 are the initial minimums. Android requires API
24 and compile SDK 35 or later. iOS requires 15 and macOS requires 12 for
URLSession. Enable outbound network access in sandboxed macOS apps.

| Platform | Default | Persistent store | Streaming upload | Built-in HTTPS pins | Protocol and reuse diagnostics |
| --- | --- | --- | --- | --- | --- |
| Android | Cronet | Filesystem | IO fallback with no pins | Native Cronet | Protocol, DNS, TCP, TLS, and reuse where available |
| iOS, macOS | URLSession | Filesystem | Yes | URLSession trust challenge | Negotiated protocol and reuse on response completion |
| Web | Browser Fetch | IndexedDB | Unsupported | Unsupported | Engine timing and byte counts |
| Windows, Linux | Dart IO | Filesystem | Yes | Unsupported | Engine timing and byte counts |

The underlying stack controls negotiation. Cronet, URLSession, and browsers
can negotiate HTTP/2 or HTTP/3 with a suitable endpoint and network. The
browser controls CORS, cookies, and its HTTP cache. Fetch cannot expose manual
redirect responses. Browser requests with application-defined credential
headers fail on redirects instead of forwarding them automatically.

The engine aborts requests on deadline, token cancellation, or shutdown.
Native fallback occurs before dispatch. It requires the fallback to satisfy the
request policy. An injected transport takes precedence and owns its declared
capabilities. The engine is responsible for closing it.

## Policies and storage

- Caching, coalescing, retries, circuit breaking, and adaptation are opt-in.
  Use a distinct `cachePartition` for every authenticated user and browser
  session. Invalidate cached data when identity or authorization changes.
- Use `openNetworkStore(location)` for a native directory or a browser database
  name. Pass it through `cacheStore` or `offlineStore`. Assign persistent stores
  to one engine owner at a time. The filesystem and browser store data locally
  using platform permissions. Use an application-provided encrypted store for
  sensitive payloads.
- Use `enqueueOffline`, `inspectOffline`, `cancelOffline`, and `flushOffline`
  for explicit offline operations. Supply credentials through an interceptor
  during replay. For writes, the server must deduplicate the supplied stable
  idempotency key. Replay is at least once across crashes. Persist only
  application-approved headers, URLs, and payloads.
- Configure `pinPolicy` on the engine with exact host names and Base64 SHA-256
  hashes of DER SubjectPublicKeyInfo values. Provide current and backup keys
  during rotation. Every pinned hop must be HTTPS and covered by the policy,
  and normal platform trust checks still apply. WebSockets cannot currently
  enforce an engine pin policy and fail closed when one is configured.
- Use `fileDownloadTarget(path)` for native resume and atomic replacement,
  or supply a `DownloadTarget.sink`. A resume requires a strong ETag and a
  valid range response. Pass a hex SHA-256 digest to verify a seekable target
  before committing it.

## Optional networking features

### Adaptive polling

```dart
final updates = engine.poll(
  NetworkRequest(
    'GET',
    jobStatusUrl,
    options: const RequestOptions(cache: CachePolicy(), deduplicate: true),
  ),
  online: connectivityChanges,
  foreground: appForegroundChanges,
  policy: PollingPolicy(
    interval: const Duration(seconds: 10),
    nextInterval: intervalForJobState,
    stopWhen: jobIsComplete,
    emitOnlyOnChange: true,
  ),
);
final subscription = updates.listen(renderJobStatus, onError: handlePollingError);
// Cancel the subscription when the screen closes.
```

Polling sends its first request when both configured signals permit it, and
waits between completed requests. Provide the initial signal values when
starting offline or in the background. Network failures are emitted on the
stream and polling retries at the configured interval. Use HTTP cache policies
for ETag and Last-Modified revalidation. Set a private partition for
credentialed reads. Equivalent in-flight reads can use engine deduplication.

### Server-side batches and dependency graphs

Use `engine.createBatcher(endpoint, codec: codec)` for a server that accepts
multiple logical operations in one POST. Implement `BatchCodec` to encode
items and decode results keyed by item ID. Submit independent operations to
the same handle within its batching window, and create separate handles for
different credential scopes. The default window is 5 ms, with up to 20 items
and 1 MiB of encoded data per envelope. Each submission has its own deadline
and cancellation. The engine aborts the HTTP request when all subscribers
leave. Once the envelope is sent, the server may still execute any of its
items. Represent partial failures in the codec's output type.

Use `engine.runBatch` with `NetworkTask.dependsOn` for client-side dependency
graphs. This validates the graph before dispatch and uses individual HTTP
requests.

### Cache dependencies

Add `CachePolicy(tags: ['preferences', 'profile'])` to an eligible read.
Use `RequestOptions(invalidateTags: ['preferences'])` for a buffered
mutation. A 2xx response invalidates matching tags in the mutation's
`cachePartition` before returning. Explicit invalidation is also available
through `engine.invalidateCacheTags(tags, partition: partition)`. With no
partition, invalidation affects public entries. Reads with different tag sets
use distinct cache entries. Tag invalidation scans stored cache metadata.

### Network health

Call `engine.checkHealth` with named endpoints you control to distinguish a
reachable service, an unexpected HTTP status, a timeout, a blocked policy, and
a transport failure. For example, probe separate internet, API, and gateway
endpoints for a connectivity report. HEAD requests follow the engine's trust
policies and disable redirects. The report includes transport timings when the
adapter supplies them. Supply optional `HealthProbe` callbacks for platform
evidence such as interface state or DNS. The engine reports unavailable
evidence explicitly. On web, CORS and browser error visibility apply.

### Progressive decoding

Use `engine.sendProgressive(request, NdjsonDecoder())` to receive independent
JSON records as they arrive, or pass `CsvDecoder()` for quoted, multiline
CSV. Both decoders enforce configurable record limits. Supply a
`StreamTransformer<List<int>, T>` for another format, such as framed binary
messages. Inspect the response status before consuming records. Consume the
stream or call `cancel()` to release the connection.

### Delta synchronization

Create one `engine.createDeltaSynchronizer(strategy, initial: snapshot)` per
dataset and credential scope. Implement `DeltaStrategy` with your server's
version or hash protocol and merge format, such as JSON Patch. Return
`null` from `applyDelta` when the server requires a full refresh. Validate
version continuity and payload integrity before returning an updated,
immutable snapshot. The synchronizer serializes refreshes and publishes a new
version only after validation. Persist snapshots through application storage
when they need to survive a restart.

## Lab and benchmarks

The [Network Engine Lab](example/) compares engine, package:http, Dio, and
direct client requests using an endpoint you supply. It also exercises five
coalesced reads followed by warm cache hits. See the
[benchmark instructions](benchmark/README.md) for reproducible runs.

### Default request path

Requests without cache, coalescing, retries, adaptive scheduling, diagnostics,
or interceptors skip those policies. An idle scheduler slot is acquired
synchronously. Buffered reads consume the transport stream directly and
expose an immutable view of the owned buffer. URLSession streams use the
adapter's backpressure controller for engine cancellation and cleanup.
Concurrency limits, deadlines, cancellation, and redirect and pin policies
still apply. The [release benchmark](benchmark/README.md#release-regression-gate)
compares this path with the underlying transport and enforces latency and
throughput budgets in CI.
