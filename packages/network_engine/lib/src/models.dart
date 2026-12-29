import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

/// Queue priority, from most urgent to least urgent.
enum RequestPriority { critical, high, normal, low, background }

/// The stage or policy that prevented a request from completing.
enum FailureKind {
  cancelled,
  timeout,
  transport,
  policy,
  closed,
  capacity,
  integrity,
}

/// A failure outside the HTTP status-code space.
class NetworkFailure implements Exception {
  const NetworkFailure(this.kind, this.message);
  final FailureKind kind;
  final String message;

  @override
  String toString() => 'NetworkFailure(${kind.name}): $message';
}

/// A cancellation signal that can be shared across operations.
class CancellationToken {
  final _listeners = <void Function()>{};
  bool _cancelled = false;
  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final listeners = _listeners.toList();
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  /// Registers a listener and returns a function that removes it.
  void Function() listen(void Function() listener) {
    if (_cancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }
}

/// Controls when an opted-in request can use or update its cache entry.
enum CacheStrategy {
  networkOnly,
  cacheFirst,
  networkFirst,
  cacheOnly,
  staleWhileRevalidate,
  staleIfError,
}

/// Explicit permission to retain an HTTP response.
class CachePolicy {
  const CachePolicy({
    this.ttl,
    this.staleFor = Duration.zero,
    this.tags = const [],
    this.strategy = CacheStrategy.cacheFirst,
  });
  const CachePolicy.staleWhileRevalidate({
    required this.ttl,
    required this.staleFor,
    this.tags = const [],
  }) : strategy = CacheStrategy.staleWhileRevalidate;
  final Duration? ttl;
  final CacheStrategy strategy;
  final Duration staleFor;

  /// Explicit, application-defined dependencies for cached responses.
  final List<String> tags;
}

/// Opt-in retry budget for replayable, idempotent requests.
class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 200),
  });
  final int maxAttempts;
  final Duration initialDelay;
}

/// Base64-encoded SHA-256 hashes of trusted SubjectPublicKeyInfo values.
class PinPolicy {
  PinPolicy(Map<String, Set<String>> hosts)
    : hosts = Map.unmodifiable(
        hosts.map((host, pins) {
          if (host.isEmpty ||
              pins.isEmpty ||
              pins.any((pin) {
                try {
                  return base64Decode(pin).length != 32;
                } on FormatException {
                  return true;
                }
              })) {
            throw ArgumentError(
              'Provide at least one SHA-256 public-key pin per host.',
            );
          }
          return MapEntry(host.toLowerCase(), Set<String>.unmodifiable(pins));
        }),
      );

  final Map<String, Set<String>> hosts;
}

/// Per-request lifecycle, scheduling, and reuse policy.
class RequestOptions {
  const RequestOptions({
    this.priority = RequestPriority.normal,
    this.timeout = const Duration(seconds: 30),
    this.cache,
    this.cachePartition,
    this.authorizationScope,
    this.deduplicate = false,
    this.retry,
    this.cancellation,
    this.pins,
    this.invalidateTags = const [],
  });
  final RequestPriority priority;
  final Duration timeout;
  final CachePolicy? cache;
  final String? cachePartition;

  /// Stable authorization context supplied by a trusted interceptor or caller.
  /// Change it whenever representation-affecting permissions change.
  final String? authorizationScope;
  final bool deduplicate;
  final RetryPolicy? retry;
  final CancellationToken? cancellation;
  final PinPolicy? pins;

  /// Invalidate these dependencies after a successful buffered write.
  final List<String> invalidateTags;

  RequestOptions withPins(PinPolicy value) => _copy(pins: value);
  RequestOptions withTimeout(Duration value) => _copy(timeout: value);
  RequestOptions withCancellation(CancellationToken value) =>
      _copy(cancellation: value);

  RequestOptions _copy({
    PinPolicy? pins,
    Duration? timeout,
    CancellationToken? cancellation,
  }) => RequestOptions(
    priority: priority,
    timeout: timeout ?? this.timeout,
    cache: cache,
    cachePartition: cachePartition,
    authorizationScope: authorizationScope,
    deduplicate: deduplicate,
    retry: retry,
    cancellation: cancellation ?? this.cancellation,
    pins: pins ?? this.pins,
    invalidateTags: invalidateTags,
  );
}

/// A buffered body is replayable. Stream bodies are consumed once.
class NetworkBody {
  NetworkBody.bytes(List<int> bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView(),
      length = bytes.length,
      _stream = null;
  NetworkBody.stream(Stream<List<int>> stream, {this.length})
    : bytes = null,
      _stream = stream;

  final Uint8List? bytes;
  final int? length;
  final Stream<List<int>>? _stream;
  bool get isStreaming => _stream != null;
  Stream<List<int>> open() => _stream ?? Stream.value(bytes!);
}

/// Immutable HTTP request description.
class NetworkRequest {
  NetworkRequest(
    String method,
    this.uri, {
    Map<String, String> headers = const {},
    this.body,
    this.options = const RequestOptions(),
    this.followRedirects = true,
    this.maxRedirects = 5,
    this.persistentConnection = true,
  }) : method = method.toUpperCase(),
       headers = headers.isEmpty
           ? const {}
           : Map.unmodifiable(
               headers.map((key, value) => MapEntry(key.toLowerCase(), value)),
             );

  NetworkRequest._transport(
    NetworkRequest source,
    this.options,
    this.followRedirects,
  ) : method = source.method,
      uri = source.uri,
      headers = source.headers,
      body = source.body,
      maxRedirects = source.maxRedirects,
      persistentConnection = source.persistentConnection;

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final NetworkBody? body;
  final RequestOptions options;
  final bool followRedirects;
  final int maxRedirects;
  final bool persistentConnection;

  NetworkRequest withHeaders(Map<String, String> headers) =>
      _copy(headers: headers);
  NetworkRequest withOptions(RequestOptions options) => _copy(options: options);

  NetworkRequest _copy({
    Map<String, String>? headers,
    RequestOptions? options,
  }) => NetworkRequest(
    method,
    uri,
    headers: headers ?? this.headers,
    body: body,
    options: options ?? this.options,
    followRedirects: followRedirects,
    maxRedirects: maxRedirects,
    persistentConnection: persistentConnection,
  );
}

NetworkRequest requestForTransport(
  NetworkRequest request,
  RequestOptions options, {
  required bool followRedirects,
}) =>
    identical(options, request.options) &&
        followRedirects == request.followRedirects
    ? request
    : NetworkRequest._transport(request, options, followRedirects);

/// Optional metrics reported when a response body completes.
class TransportMetrics {
  const TransportMetrics({
    this.protocol,
    this.reused,
    this.dns,
    this.tcp,
    this.tls,
  });
  final String? protocol;
  final bool? reused;
  final Duration? dns, tcp, tls;
}

/// Response metadata and a single-subscription body.
class NetworkStreamResponse {
  NetworkStreamResponse({
    required this.statusCode,
    required this.stream,
    this.headers = const {},
    this.contentLength,
    this.reasonPhrase,
    this.protocol,
    this.url,
    this.dnsTime,
    this.tcpTime,
    this.tlsTime,
    this.connectionReused,
    this.isRedirect = false,
    this.persistentConnection = true,
    this.cancel,
    this.completionMetrics,
  });
  final int statusCode;
  final Stream<List<int>> stream;
  final Map<String, String> headers;
  final int? contentLength;
  final String? reasonPhrase;
  final String? protocol;
  final Uri? url;
  final Duration? dnsTime;
  final Duration? tcpTime;
  final Duration? tlsTime;
  final bool? connectionReused;
  final bool isRedirect;
  final bool persistentConnection;
  final Future<void> Function()? cancel;
  final TransportMetrics Function()? completionMetrics;

  NetworkStreamResponse withStream(
    Stream<List<int>> stream, {
    Future<void> Function()? cancel,
  }) => NetworkStreamResponse(
    statusCode: statusCode,
    stream: stream,
    headers: headers,
    contentLength: contentLength,
    reasonPhrase: reasonPhrase,
    protocol: protocol,
    url: url,
    dnsTime: dnsTime,
    tcpTime: tcpTime,
    tlsTime: tlsTime,
    connectionReused: connectionReused,
    isRedirect: isRedirect,
    persistentConnection: persistentConnection,
    cancel: cancel ?? this.cancel,
    completionMetrics: completionMetrics,
  );
}

/// A fully buffered HTTP response.
class NetworkResponse {
  NetworkResponse(
    this.statusCode,
    List<int> bytes,
    Map<String, String> headers, {
    this.protocol,
    this.fromCache = false,
  }) : bytes = Uint8List.fromList(bytes).asUnmodifiableView(),
       headers = Map.unmodifiable(headers);
  NetworkResponse._owned(
    this.statusCode,
    Uint8List bytes,
    Map<String, String> headers,
    this.protocol, {
    required bool immutableHeaders,
    this.fromCache = false,
  }) : bytes = bytes.asUnmodifiableView(),
       headers = immutableHeaders
           ? headers
           : (headers.isEmpty ? const {} : Map.unmodifiable(headers));

  final int statusCode;
  final Uint8List bytes;
  final Map<String, String> headers;
  final String? protocol;
  final bool fromCache;
  String get text => utf8.decode(bytes);
  Object? json() => jsonDecode(text);
}

// Cached and original responses share immutable bytes and headers.
NetworkResponse cachedResponse(
  NetworkResponse response, {
  Map<String, String>? headers,
  String? protocol,
}) => response.fromCache && headers == null
    ? response
    : NetworkResponse._owned(
        response.statusCode,
        response.bytes,
        headers ?? response.headers,
        protocol ?? response.protocol,
        immutableHeaders: headers == null,
        fromCache: true,
      );

// The caller relinquishes an engine-owned buffer. The public constructor still
// copies caller-provided bytes.
NetworkResponse ownedResponse(
  int statusCode,
  Uint8List bytes,
  Map<String, String> headers,
  String? protocol, {
  bool immutableHeaders = false,
}) => NetworkResponse._owned(
  statusCode,
  bytes,
  headers,
  protocol,
  immutableHeaders: immutableHeaders,
);

/// Operational metrics without request URLs, headers, or contents.
class NetworkDiagnostic {
  const NetworkDiagnostic(
    this.event, {
    this.transport,
    this.fallbackFrom,
    this.queueTime,
    this.preparationTime,
    this.dispatchTime,
    this.transportHeadersTime,
    this.bodySetupTime,
    this.bodyTime,
    this.finalizationTime,
    this.headersTime,
    this.elapsed,
    this.bytes,
    this.statusCode,
    this.protocol,
    this.dnsTime,
    this.tcpTime,
    this.tlsTime,
    this.connectionReused,
  });
  final String event;
  final String? transport, fallbackFrom, protocol;
  final Duration? queueTime, headersTime, elapsed, dnsTime, tcpTime, tlsTime;

  /// Monotonic measurements for a dispatched request, when observed.
  final Duration? preparationTime,
      dispatchTime,
      transportHeadersTime,
      bodySetupTime,
      bodyTime,
      finalizationTime;
  final int? bytes, statusCode;
  final bool? connectionReused;

  double? get bytesPerSecond =>
      bytes == null || elapsed == null || elapsed!.inMicroseconds == 0
      ? null
      : bytes! * Duration.microsecondsPerSecond / elapsed!.inMicroseconds;
}
