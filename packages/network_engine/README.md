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
24 and compile SDK 36 or later. iOS requires 15 and macOS requires 12 for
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
- Request caching uses a typed, byte-bounded memory LRU by default. Configure
  encrypted persistence when cached data should survive restarts. See the
  [storage and session guide](#persistent-storage-and-session-cleanup).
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

## Persistent storage and session cleanup

The default cache holds typed records in memory. It reuses immutable response
bytes and headers. Set `cacheMemoryBytes` to size the memory tier, or to zero
to disable it. A configured persistent cache defaults to disk only. Set a
positive memory budget for an LRU in front of it.

```dart
final store = await openNetworkStore(cacheLocation);
final persistence = NetworkPersistence.encrypted(
  store,
  namespace: 'com.example.service.v1',
);
final engine = NetworkEngine(
  cachePersistence: persistence,
  cacheMemoryBytes: 4 * 1024 * 1024,
  offlinePersistence: persistence,
);
```

Use a dedicated application-owned directory on native platforms or a database
name on web. Choose a stable, unique namespace for each store and run one
engine owner per namespace. `openNetworkStore` is the raw record store. Pass it
through `NetworkPersistence` to choose a persistence policy. The existing
`cacheStore` and `offlineStore` arguments accept `MemoryNetworkStore` for
volatile storage.

Encrypted persistence uses AES-256-GCM with a new cryptographically random
96-bit nonce per write and a 128-bit tag. The authenticated data binds the
ciphertext to its version, key ID, namespace, purpose, and record ID. URLs,
bodies, headers, timestamps, partitions, tags, and offline operation details
live inside the ciphertext. A separate keyed digest masks persistent cache
lookup IDs. Encrypted records have a 63 MiB binary cache record limit. Stored
records expose size, count, and key IDs. Authentication rejects
modified records and substitutions between different IDs or scopes. A copy
of an older valid ciphertext for the same ID can still be replayed.

`NetworkPersistence.unencrypted` explicitly permits plaintext at rest. A
second opt-in through `allowSensitiveData: true` is required for private cache
partitions or an offline queue. Reserve plaintext persistence for data whose
disclosure and modification are acceptable. If encrypted storage is
unavailable, HTTP requests can proceed without a persistent cache and emit
`cache-store-error`. Offline writes fail with a policy error. The engine
never falls back to writing plaintext. Corrupt records are rejected with
sanitized `cache-record-rejected` or `offline-record-rejected` diagnostics.

### Cache identity, limits, and inspection

Choose a request's behavior through `CachePolicy.strategy`. Caching is opt-in.
`cacheFirst` serves a fresh entry, `networkFirst` revalidates before falling back,
and `cacheOnly` returns HTTP 504 on an unusable entry. `networkOnly` bypasses
engine storage. `staleWhileRevalidate` serves eligible stale data while a
deduplicated background request refreshes it. `staleIfError` permits a bounded
stale response after a transport error or a transient server failure. Request
and response directives still govern eligibility, freshness, and stale reuse.
Read `cacheUpdates` to observe stored background content changes.

By default, the cache identity uses the request URI and full representation
headers. HTTP caching directives are evaluated independently. Use
`CacheIdentityPolicy` to declare non-representation headers or query
parameters, or to add an application discriminator. Advance the policy
version whenever its matching semantics change. Credentials, tenant headers,
and common security-sensitive fields are protected. Authorization token
rotation can share a representation only when explicitly enabled and when
both the session partition and trusted `RequestOptions.authorizationScope`
match. Change the scope when permissions change. Response `Vary` takes
precedence and `Vary: *` disables caching. If a relaxed field later appears in
`Vary`, the cache verifies its original value before using the entry and
retains the most recent matching representation for that relaxed key.

Set `PersistentCacheLimits` for L2 byte, entry, response-size, and optional
partition quotas. Its default physical retention is seven days. An HTTP-stale
entry can remain available for validator revalidation until it is evicted or
its physical retention ends. L1 has its own byte limit. Only L2 accesses touch
the persistent LRU, so warm memory hits perform no persistent I/O. Native
adapters disable their response caches where configurable. Browsers retain
control of Fetch, CORS, and browser-managed HTTP caching.

`cacheStatistics()` reports L1 and L2 hits, misses, revalidations, stale
responses, avoidance estimates, byte usage, and eviction reasons. Pass
`measureCacheTimings: true` to collect lookup and write timing totals.
`inspectCache()` exposes opaque IDs, sizes, timestamps, and tiers. Use
`invalidateCacheKey`, `invalidateCache`, `invalidateCacheTags`,
`invalidateCachePartition`, or `invalidateCacheNamespace` to remove
entries. If persistent deletion fails, affected requests bypass caching
until a successful invalidation covers those entries. `cleanupCache()`
runs bounded retention maintenance, and `resetCacheStatistics()` clears counters. The Lab has a cache benchmark and
inspection panel. No inspection output includes bodies, headers, URLs, or tags.

Filesystem and IndexedDB stores write binary bodies and versioned metadata
separately. AES-GCM authenticates both under their respective record IDs.
Custom string-only stores encode the binary envelope at the boundary.
An encrypted metadata index allows invalidation without reading bodies.
A replacement writes a new body before atomically switching its metadata
pointer. On open, the index is rebuilt from metadata and orphan bodies
are removed. Normal reads and writes use the index without filesystem
scans. Older cache formats are discarded and refetched. Offline queues
retain their own format and key scope.

### Key providers

Initialize Flutter bindings before using the native provider. Key material
is managed outside the record store through
[`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage).
An application can implement `StorageKeyProvider` for its own key service.
Key IDs must be opaque and must never be assigned to different key material
within a scope. Use securely generated 32-byte keys. Keep the index key stable
across record key rotations.

| Platform | Default key storage and requirements |
| --- | --- |
| Android | Android Keystore-backed secure storage. Follow the provider's backup exclusions so a restore does not separate keys from encrypted data. |
| iOS and macOS | Keychain with device-bound accessibility when unlocked. Configure the provider's required entitlements, including Data Protection Keychain access on macOS. |
| Linux | Secret Service via libsecret. Builds need the libsecret development package, and devices need a working unlocked keyring. |
| Windows | User-scoped DPAPI-protected storage. Moving files alone to another OS account does not make them decryptable. |
| Web | Supply an application key provider for encrypted IndexedDB. Use HTTPS or a trusted local origin and keep keys out of browser storage used for records. The built-in provider fails closed on web. Same-origin scripts can access secrets available to the application. |

Keys and decrypted data are accessible to the running process. The default
native provider caches its key ring in memory and isolates persistence errors
from diagnostics. This protects records at rest against access to the cache
alone. It does not protect a compromised application process or device.

### Rotation, migration, and sign-out

1. Use `PlatformStorageKeyProvider.rotate` with `persistence.cacheKeyScope`
   or `persistence.offlineKeyScope`. A custom provider can select a new current
   key using its own mechanism.
2. Call `engine.reencryptCache()` or `engine.reencryptOffline()` to rewrite
   existing records. Keep old keys readable until the rewrite completes.
   Interrupted rewrites can be retried. Rotate record keys before a key reaches
   2³² writes. The separate `cacheIndexKeyScope` remains stable.
3. Retire the old key using the provider's key-management API. Decrypting
   records whose historical keys are missing is blocked. Offline replay stops
   when a missing key prevents preserving queue order.

Legacy plaintext cache entries cannot be authenticated. The engine discards
them on first access to the persistent cache and fetches fresh responses.
Switching a namespace from plaintext to encrypted storage also discards
the old plaintext cache for that namespace.
Call `invalidateCache()` at upgrade time to clear them proactively. Legacy
plaintext offline operations are never replayed. Inspect their count with
`countLegacyOffline()`, then use `discardLegacyOffline()` and re-enqueue
from trusted application data when needed. Removing files cannot erase
existing backups or filesystem snapshots.

Use `invalidateCachePartition(partition)` to clear a partition across both
cache tiers. On sign-out, stop producing work for the old session and await
`clearSession(partition)`. It retires that partition for caching and offline
enqueue in the current engine, blocks late requests and background refreshes
from refilling it, and cancels active replay for the partition. Use a new
partition identifier for each login, and validate the replay partition in
your auth interceptor before supplying credentials. A server may already
have received an operation that was in flight. During cleanup, unreadable
persistent records are removed because their partition cannot be verified.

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
use distinct cache entries. Tag invalidation matches typed records in memory
and authenticated metadata in persistent storage.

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
