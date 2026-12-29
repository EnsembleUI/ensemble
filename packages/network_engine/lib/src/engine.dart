import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'cache.dart';
import 'lifecycle.dart';
import 'managed_body.dart';
import 'models.dart';
import 'persistence.dart';
import 'platform.dart' as platform;
import 'realtime.dart';
import 'scheduler.dart';
import 'storage.dart';
import 'transfers.dart';
import 'transport.dart';

part 'offline.dart';
part 'polling.dart';
part 'wire_batch.dart';
part 'response_processing.dart';
part 'network_health.dart';
part 'delta_sync.dart';

/// Prepares requests before policy checks, including replayed offline requests.
typedef RequestInterceptor = FutureOr<NetworkRequest> Function(
  NetworkRequest request,
);

/// A request in a dependency batch.
class NetworkTask {
  const NetworkTask(this.request, {this.dependsOn = const []});
  final NetworkRequest request;
  final List<String> dependsOn;
}

/// Owns connections, scheduling, caches, and the lifetime of active operations.
class NetworkEngine {
  NetworkEngine({
    NetworkTransport? transport,
    NetworkStore? cacheStore,
    NetworkStore? offlineStore,
    NetworkPersistence? cachePersistence,
    NetworkPersistence? offlinePersistence,
    int? cacheMemoryBytes,
    PersistentCacheLimits persistentCacheLimits = const PersistentCacheLimits(),
    CacheIdentityPolicy? cacheIdentity,
    bool measureCacheTimings = false,
    Iterable<RequestInterceptor> interceptors = const [],
    void Function(NetworkDiagnostic)? diagnostics,
    Stream<bool>? connectivity,
    this.pinPolicy,
    int maxConcurrent = 12,
    int maxPerOrigin = 6,
    int maxQueued = 256,
    int maxTransfers = 3,
    int maxRealtime = 8,
    int maxCacheEntryBytes = 1024 * 1024,
    this.maxBufferedBytes = 16 * 1024 * 1024,
    this.offlineLimit = 128,
    this.offlineBodyLimit = 256 * 1024,
    this.circuitBreaker = false,
    bool adaptive = false,
    this.adaptiveTimeoutFloor = const Duration(seconds: 5),
  }) : _injected = transport,
       // Keep the public names explicit for analyzers without private named formals.
       // ignore: prefer_initializing_formals
       _cacheStore = _memoryOnlyStore(cacheStore),
       _cachePersistence = cachePersistence,
       // ignore: prefer_initializing_formals
       _persistentCacheLimits = persistentCacheLimits,
       // ignore: prefer_initializing_formals
       _cacheIdentity = cacheIdentity,
       // ignore: prefer_initializing_formals
       _measureCacheTimings = measureCacheTimings,
       _cacheMemoryBytes =
           cacheMemoryBytes ?? (cachePersistence == null ? 8 * 1024 * 1024 : 0),
       _offlineMemory = _memoryOnlyStore(offlineStore),
       _offlinePersistence = offlinePersistence,
       // ignore: prefer_initializing_formals
       _diagnostics = diagnostics,
       _interceptors = List.unmodifiable(interceptors),
       _scheduler = RequestScheduler(
         maxConcurrent,
         maxPerOrigin,
         adaptive,
         maxQueued,
       ),
       _transfers = RequestScheduler(
         maxTransfers,
         maxTransfers,
         false,
         maxQueued,
       ),
       _realtime = RequestScheduler(maxRealtime, maxRealtime, false, maxQueued),
       _maxCacheEntryBytes = maxCacheEntryBytes {
    if (_cacheMemoryBytes < 0 ||
        (cacheStore != null &&
            (cachePersistence != null || cacheMemoryBytes != null)) ||
        (offlineStore != null && offlinePersistence != null)) {
      throw ArgumentError('Configure one storage policy per cache or queue.');
    }
    if (offlinePersistence != null && !offlinePersistence.allowSensitiveData) {
      throw ArgumentError('Offline persistence must permit sensitive records.');
    }
    if (maxBufferedBytes < 1 ||
        maxCacheEntryBytes < 1 ||
        offlineLimit < 1 ||
        offlineBodyLimit < 1 ||
        adaptiveTimeoutFloor <= Duration.zero) {
      throw ArgumentError('Buffer, queue and timeout limits must be positive.');
    }
    _connectivity = connectivity?.distinct().listen((online) {
      if (online && !_closed && _offline != null) {
        unawaited(
          flushOffline().then<void>(
            (_) {},
            onError: (Object _, StackTrace _) {
              _emit(const NetworkDiagnostic('offline-store-error'));
            },
          ),
        );
      }
    });
  }

  final PinPolicy? pinPolicy;
  final int maxBufferedBytes, offlineLimit, offlineBodyLimit;
  final bool circuitBreaker;
  final Duration adaptiveTimeoutFloor;
  final List<RequestInterceptor> _interceptors;
  final RequestScheduler _scheduler, _transfers, _realtime;
  final MemoryNetworkStore? _cacheStore, _offlineMemory;
  final NetworkPersistence? _cachePersistence, _offlinePersistence;
  final int _maxCacheEntryBytes, _cacheMemoryBytes;
  final PersistentCacheLimits _persistentCacheLimits;
  final CacheIdentityPolicy? _cacheIdentity;
  final bool _measureCacheTimings;
  HttpCache? _initializedCache;
  HttpCache get _cache => _initializedCache ??= _createCache();

  HttpCache _createCache() => HttpCache(
    maxEntryBytes: _maxCacheEntryBytes,
    memoryBytes: _cacheMemoryBytes,
    sharedMemory: _cacheStore,
    limits: _persistentCacheLimits,
    identity: _cacheIdentity,
    measureTimings: _measureCacheTimings,
    persistence: _cachePersistence == null
        ? null
        : PersistentRecords(
            _cachePersistence,
            'cache',
            () => _emit(const NetworkDiagnostic('cache-record-rejected')),
            format: 2,
          ),
    onLegacyDiscarded: () =>
        _emit(const NetworkDiagnostic('legacy-cache-discarded')),
  );
  late final NetworkStore? _offline = _offlinePersistence == null
      ? _offlineMemory
      : PersistentRecords(
          _offlinePersistence,
          'offline',
          () => _emit(const NetworkDiagnostic('offline-record-rejected')),
        );
  final NetworkTransport? _injected;
  final void Function(NetworkDiagnostic)? _diagnostics;
  final _active = <RequestLifetime>{};
  final _streams = <Future<void> Function()>{};
  final _sockets = <SocketSession>{};
  final _sseSessions = <CancellationToken>{};
  late final _coalesced = <String, _SharedRequest>{};
  final _refreshing = <String, _CacheRefresh>{};
  StreamController<CacheUpdate>? _cacheUpdates;
  final _debounced = <String, CancellationToken>{};
  late final _breakers = <String, _Breaker>{};
  final _offlineActive = <String, (String?, CancellationToken)>{};
  int _offlineSessionEpoch = 0;
  late final _closedSessions = <String>{};
  int _cacheEpoch = 0;
  Future<void> _cacheWrites = Future.value();
  List<_CacheInvalidation>? _cacheInvalidations;
  Future<void> _offlineOperations = Future.value();
  Future<List<OfflineResult>>? _flush;
  StreamSubscription<bool>? _connectivity;
  final _retired = <NetworkTransport>{};
  NetworkTransport? _primary, _fallback;
  Future<void>? _closing;
  bool _closed = false;

  /// A package:http facade over this engine.
  late final http.Client client = _EngineClient(this);

  NetworkTransport get _selected {
    _checkOpen();
    return _primary ??= _initializeTransport();
  }

  /// Capabilities of the active primary adapter.
  TransportCapabilities get capabilities => _selected.capabilities;
  String get transportName => _selected.name;

  NetworkTransport _initializeTransport() {
    if (_injected case final transport?) return transport;
    try {
      return pinPolicy == null
          ? createPlatformTransport(
              collectTransportMetrics: _diagnostics != null,
            )
          : platform.defaultTransport(
              pinPolicy,
              collectMetrics: _diagnostics != null,
            );
    } catch (_) {
      if (pinPolicy != null) {
        throw const NetworkFailure(
          FailureKind.policy,
          'Could not initialize the pinned transport.',
        );
      }
      final replacement = platform.fallbackTransport();
      if (replacement == null) {
        throw const NetworkFailure(
          FailureKind.transport,
          'Could not initialize the platform transport.',
        );
      }
      _emit(
        NetworkDiagnostic(
          'transport-fallback',
          transport: replacement.name,
          fallbackFrom: platform.preferredTransportName,
        ),
      );
      return replacement;
    }
  }

  void _emit(NetworkDiagnostic diagnostic) {
    try {
      _diagnostics?.call(diagnostic);
    } catch (_) {
      // Observers cannot interrupt network operations or prevent cleanup.
    }
  }

  void _checkOpen() {
    if (_closed) {
      throw const NetworkFailure(
        FailureKind.closed,
        'Network engine is closed.',
      );
    }
  }

  RequestLifetime _begin(
    RequestOptions options, {
    CancellationToken? extra,
    bool unlimited = false,
  }) {
    final timing = _diagnostics == null ? null : RequestTiming();
    _checkOpen();
    final lifetime = RequestLifetime(
      unlimited
          ? null
          : _scheduler.deadline(options.timeout, adaptiveTimeoutFloor),
      options.cancellation,
      extra,
    );
    lifetime.timing = timing;
    _active.add(lifetime);
    return lifetime;
  }

  void _end(RequestLifetime lifetime) {
    lifetime.dispose();
    _active.remove(lifetime);
  }

  Future<NetworkRequest> _prepare(
    NetworkRequest request,
    RequestLifetime lifetime,
  ) async {
    lifetime.check();
    final requiredPins = request.options.pins;
    final idempotencyKey = request.headers['idempotency-key'];
    for (final interceptor in _interceptors) {
      request = await lifetime.wait(Future.sync(() => interceptor(request)));
    }
    if (requiredPins != null &&
            !identical(requiredPins, request.options.pins) ||
        idempotencyKey != null &&
            idempotencyKey != request.headers['idempotency-key']) {
      throw const NetworkFailure(
        FailureKind.policy,
        'An interceptor changed a required security or replay policy.',
      );
    }
    _validateUri(request.uri);
    return request;
  }

  void _validateUri(Uri uri) {
    if (!const {'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw const NetworkFailure(
        FailureKind.policy,
        'An HTTP(S) URL without embedded credentials is required.',
      );
    }
  }

  void _verifyPins(NetworkRequest request, NetworkTransport adapter) {
    final requested = request.options.pins;
    if (requested != null &&
        (_injected == null || pinPolicy != null) &&
        !identical(requested, pinPolicy)) {
      throw const NetworkFailure(
        FailureKind.policy,
        'Set native pin policy when constructing the engine.',
      );
    }
    final pins = pinPolicy ?? requested;
    if (pins != null &&
        (!adapter.capabilities.publicKeyPinning ||
            request.uri.scheme != 'https' ||
            !pins.hosts.containsKey(request.uri.host.toLowerCase()))) {
      throw const NetworkFailure(
        FailureKind.policy,
        'The transport or destination cannot enforce the pin policy.',
      );
    }
  }

  NetworkTransport _pick(NetworkRequest request) {
    var adapter = _selected;
    if (pinPolicy != null || request.options.pins != null) {
      _verifyPins(request, adapter);
    }
    if (request.body?.isStreaming == true &&
        !adapter.capabilities.streamingUpload) {
      final replacement =
          _injected == null && pinPolicy == null && request.options.pins == null
          ? _fallback ??= platform.fallbackTransport()
          : null;
      if (replacement == null || !replacement.capabilities.streamingUpload) {
        throw const NetworkFailure(
          FailureKind.policy,
          'The selected transport cannot stream uploads.',
        );
      }
      _emit(
        NetworkDiagnostic(
          'transport-fallback',
          transport: replacement.name,
          fallbackFrom: adapter.name,
        ),
      );
      adapter = replacement;
    }
    return adapter;
  }

  /// Executes a buffered GET.
  Future<NetworkResponse> get(
    String url, {
    Map<String, String> headers = const {},
    RequestOptions options = const RequestOptions(),
  }) => request(
    NetworkRequest('GET', Uri.parse(url), headers: headers, options: options),
  );

  /// Executes a buffered request, applying eligible retry and cache policies.
  Future<NetworkResponse> request(NetworkRequest request) => _request(request);

  Future<NetworkResponse> _request(
    NetworkRequest request, {
    CancellationToken? extra,
  }) async {
    final lifetime = _begin(request.options, extra: extra);
    // Interceptors can suspend and add a cache policy. Capture the barrier
    // before awaiting them so pre-invalidation requests cannot refill a cache.
    int? beforePreparation;
    try {
      if (_interceptors.isEmpty) {
        _validateUri(request.uri);
      } else {
        beforePreparation = lifetime.cacheGeneration = _cacheEpoch;
        request = await _prepare(request, lifetime);
      }
      final cacheControl = request.headers['cache-control'];
      final requestDirectives = cacheControl == null
          ? const <String, String?>{}
          : cacheDirectives(cacheControl);
      final localOnly =
          (cacheControl != null &&
              requestDirectives.containsKey('only-if-cached')) ||
          request.options.cache?.strategy == CacheStrategy.cacheOnly;
      final invalidations = request.options.invalidateTags;
      if (!localOnly &&
          invalidations.isNotEmpty &&
          request.method != 'GET' &&
          request.method != 'HEAD' &&
          request.method != 'OPTIONS' &&
          request.method != 'TRACE') {
        final result = await _buffered(request, lifetime, null, null);
        if (result.statusCode >= 200 && result.statusCode < 300) {
          await lifetime.wait(
            invalidateCacheTags(
              invalidations,
              partition: request.options.cachePartition,
            ),
          );
        }
        return result;
      }
      if (!request.options.deduplicate &&
          (request.options.cache == null ||
              request.options.cache?.strategy == CacheStrategy.networkOnly)) {
        if (localOnly) return NetworkResponse(504, const [], const {});
        return await _buffered(request, lifetime, null, null);
      }
      final adapter = _pick(request);
      final caching =
          request.options.cache != null &&
          pinPolicy == null &&
          HttpCache.eligible(
            request,
            ambientCredentials: adapter.capabilities.ambientCredentials,
          );
      final partition = request.options.cachePartition;
      final key =
          caching && (partition == null || !_closedSessions.contains(partition))
          ? _cache.key(request)
          : null;
      final cacheEpoch = key == null ? null : beforePreparation ?? _cacheEpoch;
      lifetime.cacheGeneration = cacheEpoch;
      CacheRecord? record;
      CacheRecord? errorFallback;
      if (key != null) {
        try {
          final barrier = _matchingInvalidation(request, key);
          if (barrier?.pending case final pending?) {
            await lifetime.wait(pending);
          }
          if (_cacheCurrent(request, key, cacheEpoch!)) {
            final lookup = _cache.lookup(key, request);
            if (lookup is Future<CacheRecord?>) {
              final stored = await lifetime.wait(lookup);
              if (stored != null && _cacheCurrent(request, key, cacheEpoch)) {
                _cache.promote(key, stored);
                record = stored;
              }
            } else {
              record = lookup;
            }
          }
        } catch (_) {
          lifetime.check();
          _emit(const NetworkDiagnostic('cache-store-error'));
        }
        if (record != null) {
          final policy = request.options.cache!;
          final freshness = record.freshness(policy, platform.parseHttpDate);
          final requested = int.tryParse(requestDirectives['max-age'] ?? '');
          final minimum =
              int.tryParse(requestDirectives['min-fresh'] ?? '') ?? 0;
          var age = record.age(platform.parseHttpDate);
          if (minimum > 0) age += Duration(seconds: minimum);
          final revalidate =
              record.directives.containsKey('no-cache') ||
              requestDirectives.containsKey('no-cache') ||
              requested == 0 ||
              (requested != null && age > Duration(seconds: requested));
          final fresh = !revalidate && age < freshness;
          final networkFirst =
              policy.strategy == CacheStrategy.networkFirst && !localOnly;
          if (fresh && !networkFirst) {
            _cache.avoided(record);
            _emit(const NetworkDiagnostic('cache-hit'));
            return record.response;
          }
          final refresh =
              policy.strategy == CacheStrategy.cacheFirst ||
              policy.strategy == CacheStrategy.staleWhileRevalidate ||
              policy.strategy == CacheStrategy.cacheOnly;
          if (!revalidate &&
              refresh &&
              age < freshness + record.staleWindow(policy)) {
            _cache.avoided(
              record,
              stale: true,
              networkAvoided: localOnly || _refreshing.containsKey(key),
            );
            _emit(const NetworkDiagnostic('cache-stale'));
            if (!localOnly) _refresh(key, request, record, cacheEpoch!);
            return record.response;
          }
          if (!revalidate &&
              (networkFirst || policy.strategy == CacheStrategy.staleIfError) &&
              (fresh ||
                  age <
                      freshness + record.staleWindow(policy, onError: true))) {
            errorFallback = record;
          }
        } else {
          _cache.stat('miss');
        }
        _emit(const NetworkDiagnostic('cache-miss'));
      }
      if (localOnly) return NetworkResponse(504, const [], const {});
      final options = request.options;
      if (!options.deduplicate ||
          !safeRead(request) ||
          (adapter.capabilities.ambientCredentials &&
              options.cachePartition == null)) {
        if (errorFallback case final fallback?) {
          return await _bufferedWithStaleFallback(
            request,
            lifetime,
            key!,
            fallback,
            cacheEpoch!,
          );
        }
        return await _buffered(request, lifetime, key, record, cacheEpoch);
      }
      final sharedKey = digest([
        key == null
            ? null
            : _cacheCurrent(request, key, cacheEpoch!)
            ? _matchingInvalidation(request, key)?.generation
            : cacheEpoch,
        HttpCache.requestKey(request),
        options.priority.index,
        options.cache?.ttl?.inMicroseconds,
        options.cache?.staleFor.inMicroseconds,
        options.cache?.strategy.index,
        options.retry?.maxAttempts,
        options.retry?.initialDelay.inMicroseconds,
        options.pins?.hosts.toString(),
        request.followRedirects,
        request.maxRedirects,
        request.persistentConnection,
      ]);
      final shared = _coalesced.putIfAbsent(sharedKey, () {
        final work = _begin(const RequestOptions(), unlimited: true)
          ..cacheGeneration = cacheEpoch;
        final entry = _SharedRequest(work);
        final fallback = errorFallback;
        final operation = fallback == null
            ? _buffered(request, work, key, record, cacheEpoch)
            : _bufferedWithStaleFallback(
                request,
                work,
                key!,
                fallback,
                cacheEpoch!,
              );
        entry.response = operation.whenComplete(() {
          if (identical(_coalesced[sharedKey], entry)) {
            _coalesced.remove(sharedKey);
          }
          _end(work);
        });
        return entry;
      });
      shared.subscribers++;
      try {
        return await lifetime.wait(shared.response);
      } finally {
        if (--shared.subscribers == 0) {
          if (identical(_coalesced[sharedKey], shared)) {
            _coalesced.remove(sharedKey);
          }
          shared.lifetime.stop(
            FailureKind.cancelled,
            'No coalesced subscribers remain.',
          );
        }
      }
    } finally {
      _end(lifetime);
    }
  }

  Future<NetworkResponse> _bufferedWithStaleFallback(
    NetworkRequest request,
    RequestLifetime lifetime,
    String key,
    CacheRecord prior,
    int generation,
  ) async {
    NetworkResponse? response;
    try {
      response = await _buffered(request, lifetime, key, prior, generation);
      if (!const {500, 502, 503, 504}.contains(response.statusCode)) {
        return response;
      }
    } on NetworkFailure catch (error) {
      if (error.kind != FailureKind.transport) rethrow;
      lifetime.check();
      if (!_cacheCurrent(request, key, generation)) rethrow;
    }
    if (!_cacheCurrent(request, key, generation)) {
      return response ??
          (throw const NetworkFailure(
            FailureKind.cancelled,
            'The cache entry was invalidated.',
          ));
    }
    _cache.stat('error-fallback');
    if (prior.age(platform.parseHttpDate) >=
        prior.freshness(request.options.cache!, platform.parseHttpDate)) {
      _cache.stat('stale-served');
    }
    _emit(const NetworkDiagnostic('cache-stale-if-error'));
    return prior.response;
  }

  void _refresh(
    String key,
    NetworkRequest request,
    CacheRecord record,
    int cacheEpoch,
  ) {
    if (_refreshing.containsKey(key)) return;
    final original = request.options;
    final background = request.withOptions(
      RequestOptions(
        priority: RequestPriority.background,
        timeout: original.timeout,
        cache: original.cache,
        cachePartition: original.cachePartition,
        authorizationScope: original.authorizationScope,
        retry: original.retry,
        cancellation: original.cancellation,
      ),
    );
    final lifetime = _begin(background.options)..cacheGeneration = cacheEpoch;
    final refresh = _CacheRefresh(key, request, lifetime);
    _refreshing[key] = refresh;
    refresh.work = () async {
      try {
        final updated = await _buffered(
          background,
          lifetime,
          key,
          record,
          cacheEpoch,
          _cacheUpdates?.hasListener == true
              ? (update) {
                  if (!update.fromCache &&
                      !_sameBody(record.response.bytes, update.bytes)) {
                    _cacheUpdates!.add(CacheUpdate(key));
                  }
                }
              : null,
        );
        if (updated.statusCode != 200) _cache.stat('refresh-failure');
      } catch (_) {
        if (!lifetime.isStopped) {
          _cache.stat('refresh-failure');
          _emit(const NetworkDiagnostic('cache-refresh-error'));
        }
      } finally {
        _end(lifetime);
        if (identical(_refreshing[key], refresh)) _refreshing.remove(key);
      }
    }();
  }

  /// Sanitized notifications for successful background responses.
  Stream<CacheUpdate> get cacheUpdates {
    _checkOpen();
    return (_cacheUpdates ??= StreamController<CacheUpdate>.broadcast()).stream;
  }

  Future<CacheStatistics> cacheStatistics() {
    _checkOpen();
    return _cache.statistics();
  }

  Future<List<CacheEntryInfo>> inspectCache() {
    _checkOpen();
    return _cache.inspect();
  }

  void resetCacheStatistics() {
    _checkOpen();
    _initializedCache?.resetStatistics();
  }

  Future<int> cleanupCache({int maxEntries = 128}) {
    _checkOpen();
    if (maxEntries < 1) throw ArgumentError.value(maxEntries, 'maxEntries');
    return _cache.cleanup(maxEntries);
  }

  /// Invalidates cached responses for a URI, or all responses when omitted.
  Future<void> invalidateCache([Uri? uri]) {
    _checkOpen();
    return _invalidate(
      uri == null
          ? const CacheSelection.all()
          : CacheSelection.uri(_cache.canonicalUri(uri)),
    );
  }

  /// Invalidates matching dependencies in the specified partition.
  ///
  /// Omitting [partition] targets entries in the public partition.
  Future<void> invalidateCacheTags(Iterable<String> tags, {String? partition}) {
    _checkOpen();
    final selected = tags.toSet();
    if (selected.isEmpty) return Future.value();
    return _invalidate(CacheSelection.tags(selected, partition));
  }

  /// Removes all entries from a private partition, or the public partition
  /// when [partition] is null. Old requests and refreshes cannot refill it.
  Future<void> invalidateCachePartition(String? partition) {
    _checkOpen();
    return _invalidate(CacheSelection.partition(partition));
  }

  /// On sign-out, stop producing work for this partition, then clear cached
  /// responses and remove or cancel queued offline operations for the session.
  Future<void> clearSession(String partition) async {
    _checkOpen();
    if (partition.isEmpty) {
      throw ArgumentError('A session partition is required.');
    }
    _closedSessions.add(partition);
    await Future.wait([
      invalidateCachePartition(partition),
      if (_offline != null) _clearOfflinePartition(partition),
    ]);
  }

  /// Removes a record by the opaque key returned by [inspectCache].
  Future<void> invalidateCacheKey(String key) {
    _checkOpen();
    return _invalidate(CacheSelection.key(key));
  }

  /// Removes all entries owned by the indicated engine cache namespace.
  Future<void> invalidateCacheNamespace(String namespace) {
    _checkOpen();
    return namespace == (_cachePersistence?.namespace ?? 'memory')
        ? invalidateCache()
        : Future.value();
  }

  /// Rewrites encrypted records with the provider's current cache key.
  /// Keep retired keys until this operation completes successfully.
  Future<int> reencryptCache() {
    _checkOpen();
    final operation = _cacheWrites.then((_) => _cache.reencrypt());
    _cacheWrites = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  _CacheInvalidation? _matchingInvalidation(
    NetworkRequest request,
    String key,
  ) {
    final events = _cacheInvalidations;
    if (events == null) return null;
    _CacheInvalidation? latest;
    for (var i = events.length - 1; i >= 0; i--) {
      final event = events[i];
      if (!_matchesCache(event.selection, request, key)) continue;
      if (event.failed) return event;
      latest ??= event;
    }
    return latest;
  }

  bool _matchesCache(
    CacheSelection selection,
    NetworkRequest request,
    String key,
  ) => selection.matches(
    key,
    selection.uri == null ? '' : _cache.canonicalUri(request.uri),
    request.options.cachePartition,
    request.options.cache?.tags ?? const [],
  );

  bool _cacheCurrent(NetworkRequest request, String key, int generation) {
    final invalidation = _matchingInvalidation(request, key);
    return invalidation == null ||
        !invalidation.failed && invalidation.generation <= generation;
  }

  Future<void> _invalidate(CacheSelection selection) {
    final events = _cacheInvalidations ??= [];
    var oldest = _cacheEpoch;
    for (final life in _active) {
      if (life.cacheGeneration case final generation?
          when generation < oldest) {
        oldest = generation;
      }
    }
    events.removeWhere(
      (event) =>
          !event.failed && event.pending == null && event.generation <= oldest,
    );
    final event = _CacheInvalidation(selection, ++_cacheEpoch);
    events.add(event);
    final pending = _mutateCache(() => _cache.invalidate(selection));
    event.pending = pending;
    for (final refresh in _refreshing.values.toList()) {
      if (_matchesCache(selection, refresh.request, refresh.key) &&
          (selection.filterPartition &&
              _closedSessions.contains(
                refresh.request.options.cachePartition,
              ))) {
        refresh.lifetime.stop(
          FailureKind.cancelled,
          'The cache session was cleared.',
        );
      }
    }
    return pending.then<void>(
      (_) {
        event.pending = null;
        for (final previous in events) {
          if (previous.generation < event.generation &&
              previous.failed &&
              selection.covers(previous.selection)) {
            previous.failed = false;
          }
        }
      },
      onError: (Object error, StackTrace stack) {
        event.pending = null;
        event.failed = true;
        Error.throwWithStackTrace(error, stack);
      },
    );
  }

  Future<T> _mutateCache<T>(Future<T> Function() operation) {
    final pending = _cacheWrites.then((_) => operation());
    _cacheWrites = pending.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return pending;
  }

  Future<NetworkResponse> _buffered(
    NetworkRequest request,
    RequestLifetime life,
    String? key,
    CacheRecord? prior, [
    int? cacheEpoch,
    void Function(NetworkResponse)? onCacheWrite,
  ]) async {
    if (prior != null) {
      request = request.withHeaders({
        ...request.headers,
        ...prior.validators(),
      });
    }
    final (response, complete) = await _openRaw(request, life, _scheduler);
    final Uint8List bytes;
    try {
      bytes = await _readBody(response, life);
    } catch (_) {
      complete(0, true);
      rethrow;
    }
    if (life.timing case final timing?) timing.bodyFinished = timing.elapsed;
    if (prior != null &&
        response.statusCode == 304 &&
        !_cacheCurrent(request, key!, cacheEpoch!)) {
      complete(bytes.length, false);
      throw const NetworkFailure(
        FailureKind.cancelled,
        'The cache entry was invalidated.',
      );
    }
    final protocol =
        response.completionMetrics?.call().protocol ?? response.protocol;
    final result = prior != null && response.statusCode == 304
        ? cachedResponse(
            prior.response,
            headers: {
              for (final entry in prior.response.headers.entries)
                if (entry.key != 'age' && entry.key != 'date')
                  entry.key: entry.value,
              for (final entry in response.headers.entries)
                if (!const {
                  'content-length',
                  'transfer-encoding',
                  'connection',
                  'keep-alive',
                }.contains(entry.key))
                  entry.key: entry.value,
            },
            protocol: protocol,
          )
        : ownedResponse(
            response.statusCode,
            bytes,
            response.headers,
            protocol,
            immutableHeaders: response is ManagedStreamResponse,
          );
    complete(bytes.length, false);
    if (key != null &&
        (result.statusCode == 200 || !_transientStatus(result.statusCode))) {
      if (result.fromCache) {
        _cache.stat('revalidated');
        _cache.stat('bytes-avoided', result.bytes.length);
      }
      try {
        final written = await life.wait(
          _mutateCache(() async {
            if (_cacheCurrent(request, key, cacheEpoch!) && !life.isStopped) {
              return _cache.save(key, request, result);
            }
            return false;
          }),
        );
        if (written && _cacheCurrent(request, key, cacheEpoch!)) {
          onCacheWrite?.call(result);
        }
      } catch (_) {
        life.check();
        _emit(const NetworkDiagnostic('cache-store-error'));
      }
    }
    return result;
  }

  Future<Uint8List> _readBody(
    NetworkStreamResponse response,
    RequestLifetime life,
  ) async {
    if (life.timing case final timing?) timing.bodyStarted = timing.elapsed;
    final output = BytesBuilder(
      copy: response is! ManagedStreamResponse || !response.ownsChunks,
    );
    final body = Completer<Uint8List>();
    StreamSubscription<List<int>>? subscription;
    try {
      life.check();
      subscription = response.stream.listen(
        (chunk) {
          if (body.isCompleted) return;
          if (chunk.length > maxBufferedBytes - output.length) {
            body.completeError(
              const NetworkFailure(
                FailureKind.capacity,
                'Buffered response limit exceeded.',
              ),
            );
            return;
          }
          output.add(chunk);
        },
        onDone: () {
          if (!body.isCompleted) body.complete(output.takeBytes());
        },
        onError: (Object _, StackTrace _) {
          if (!body.isCompleted) {
            body.completeError(
              life.failure ??
                  const NetworkFailure(
                    FailureKind.transport,
                    'Response body failed.',
                  ),
            );
          }
        },
      );
      final bytes = await life.wait(body.future);
      life.check();
      return bytes;
    } catch (_) {
      try {
        if (subscription == null) {
          await _discard(response);
        } else {
          await subscription.cancel();
        }
      } catch (_) {
        _emit(const NetworkDiagnostic('stream-cleanup-error'));
      }
      rethrow;
    }
  }

  /// Returns headers and a single-subscription response body. Consume or cancel it.
  Future<NetworkStreamResponse> send(NetworkRequest request) =>
      _stream(request, _scheduler);

  Future<NetworkStreamResponse> _stream(
    NetworkRequest request,
    RequestScheduler scheduler, {
    bool realtime = false,
  }) async {
    final life = _begin(request.options, unlimited: realtime);
    Timer? handshake;
    if (realtime) {
      handshake = Timer(
        request.options.timeout,
        () => life.stop(
          FailureKind.timeout,
          'Real-time handshake deadline exceeded.',
        ),
      );
    }
    try {
      if (_interceptors.isEmpty) {
        _validateUri(request.uri);
      } else {
        request = await _prepare(request, life);
      }
      final (response, complete) = await _openRaw(request, life, scheduler);
      if (life.timing case final timing?) timing.bodyStarted = timing.elapsed;
      return _bind(response, life, (bytes, failed) {
        if (life.timing case final timing?) {
          timing.bodyFinished = timing.elapsed;
        }
        _end(life);
        complete(bytes, failed);
      }, countBytes: _diagnostics != null || scheduler.adaptive);
    } catch (_) {
      _end(life);
      rethrow;
    } finally {
      handshake?.cancel();
    }
  }

  Future<(NetworkStreamResponse, void Function(int, bool))> _openRaw(
    NetworkRequest request,
    RequestLifetime life,
    RequestScheduler scheduler,
  ) async {
    final policy = request.options.retry;
    if (policy == null &&
        !circuitBreaker &&
        !scheduler.adaptive &&
        _diagnostics == null) {
      life.check();
      var origin = request.uri.origin;
      var release =
          scheduler.tryReserve(origin) ??
          await scheduler.reserve(origin, request.options.priority, life);
      try {
        life.check();
        final (response, _) = await _dispatch(request, _pick(request), life, (
          nextOrigin,
        ) async {
          release();
          origin = nextOrigin;
          release =
              scheduler.tryReserve(origin) ??
              await scheduler.reserve(origin, request.options.priority, life);
        });
        return (response, (_, _) => release());
      } catch (error) {
        release();
        throw _requestFailure(error, life);
      }
    }
    final timing = life.timing;
    if (timing != null) timing.prepared ??= timing.elapsed;
    final trackTiming = _diagnostics != null || scheduler.adaptive;
    final attempts =
        policy != null &&
            request.body?.isStreaming != true &&
            const {
              'GET',
              'HEAD',
              'PUT',
              'DELETE',
              'OPTIONS',
            }.contains(request.method)
        ? policy.maxAttempts.clamp(1, 10)
        : 1;
    for (var attempt = 0; ; attempt++) {
      life.check();
      var origin = request.uri.origin;
      final queued = trackTiming ? (Stopwatch()..start()) : null;
      var release =
          scheduler.tryReserve(origin) ??
          await scheduler.reserve(origin, request.options.priority, life);
      var queueTime = queued?.elapsed ?? Duration.zero;
      if (timing != null) timing.reserved = timing.elapsed;
      final sent = trackTiming ? (Stopwatch()..start()) : null;
      NetworkStreamResponse response;
      NetworkTransport adapter;
      var probing = false;
      try {
        life.check();
        adapter = _pick(request);
        if (circuitBreaker) probing = _checkBreaker(origin);
        (response, adapter) = await _dispatch(request, adapter, life, (
          nextOrigin,
        ) async {
          _observeBreaker(origin, false);
          release();
          probing = false;
          origin = nextOrigin;
          final wait = trackTiming ? (Stopwatch()..start()) : null;
          release =
              scheduler.tryReserve(nextOrigin) ??
              await scheduler.reserve(
                nextOrigin,
                request.options.priority,
                life,
              );
          if (wait != null) queueTime += wait.elapsed;
          if (timing != null) timing.reserved = timing.elapsed;
          life.check();
          if (circuitBreaker) probing = _checkBreaker(nextOrigin);
        });
      } catch (error) {
        release();
        final failure = _requestFailure(error, life);
        if (probing && failure.kind != FailureKind.transport) {
          _breakers[origin]?.probing = false;
        }
        if (failure.kind == FailureKind.transport) {
          _observeBreaker(origin, true);
          if (scheduler.adaptive) scheduler.observe(sent!.elapsed, 0, true);
          if (attempt + 1 < attempts) {
            await _backoff(life, policy!, attempt);
            continue;
          }
        }
        throw failure;
      }
      final failed = _transientStatus(response.statusCode);
      final headersTime = sent?.elapsed ?? Duration.zero;
      if (failed && attempt + 1 < attempts) {
        try {
          await _discard(response);
        } finally {
          release();
        }
        _observeBreaker(origin, true);
        scheduler.observe(headersTime, 0, true);
        await _backoff(life, policy!, attempt, response.headers['retry-after']);
        continue;
      }
      _observeBreaker(origin, failed);
      final finalResponse = response;
      final transport = adapter.name;
      return (
        response,
        (bytes, errored) {
          release();
          final interrupted = life.failure?.kind;
          scheduler.observe(
            headersTime,
            bytes,
            failed ||
                (errored &&
                    interrupted != FailureKind.cancelled &&
                    interrupted != FailureKind.closed),
          );
          if (_diagnostics == null) return;
          final metrics = finalResponse.completionMetrics?.call();
          _emit(
            NetworkDiagnostic(
              'request',
              transport: transport,
              queueTime: queueTime,
              preparationTime: timing?.prepared,
              dispatchTime: _durationBetween(
                timing?.reserved,
                timing?.dispatched,
              ),
              transportHeadersTime: _durationBetween(
                timing?.dispatched,
                timing?.headers,
              ),
              bodySetupTime: _durationBetween(
                timing?.headers,
                timing?.bodyStarted,
              ),
              bodyTime: _durationBetween(
                timing?.bodyStarted,
                timing?.bodyFinished,
              ),
              finalizationTime: _durationBetween(
                timing?.bodyFinished,
                timing?.elapsed,
              ),
              headersTime: headersTime,
              elapsed: sent!.elapsed,
              bytes: bytes,
              statusCode: finalResponse.statusCode,
              protocol: metrics?.protocol ?? finalResponse.protocol,
              dnsTime: metrics?.dns ?? finalResponse.dnsTime,
              tcpTime: metrics?.tcp ?? finalResponse.tcpTime,
              tlsTime: metrics?.tls ?? finalResponse.tlsTime,
              connectionReused:
                  metrics?.reused ?? finalResponse.connectionReused,
            ),
          );
        },
      );
    }
  }

  NetworkFailure _requestFailure(Object error, RequestLifetime life) =>
      life.failure ??
      (error is NetworkFailure
          ? error
          : const NetworkFailure(
              FailureKind.transport,
              'HTTP transport failed.',
            ));

  Future<(NetworkStreamResponse, NetworkTransport)> _dispatch(
    NetworkRequest request,
    NetworkTransport adapter,
    RequestLifetime life,
    Future<void> Function(String origin) changeOrigin,
  ) async {
    for (var hop = 0; ; hop++) {
      life.check();
      final manual = adapter.capabilities.manualRedirects;
      final useBrowserRedirect =
          pinPolicy == null &&
          request.options.pins == null &&
          !manual &&
          request.followRedirects &&
          request.headers.keys.every(
            const {'accept', 'accept-language', 'content-language'}.contains,
          ) &&
          safeRead(request);
      final outgoing = requestForTransport(
        request,
        pinPolicy == null
            ? request.options
            : request.options.withPins(pinPolicy!),
        followRedirects: useBrowserRedirect,
      );
      final timing = life.timing;
      if (timing != null) timing.dispatched = timing.elapsed;
      final pending = adapter.send(outgoing, life.abort);
      late final NetworkStreamResponse response;
      try {
        response = await life.wait(pending);
        if (timing != null) timing.headers = timing.elapsed;
      } on TransportUnavailable {
        final replacement =
            _injected == null &&
                pinPolicy == null &&
                request.options.pins == null
            ? (_fallback ??= platform.fallbackTransport())
            : null;
        if (replacement == null ||
            identical(adapter, replacement) ||
            (request.body?.isStreaming == true &&
                !replacement.capabilities.streamingUpload)) {
          throw const NetworkFailure(
            FailureKind.transport,
            'No capable transport is available.',
          );
        }
        life.check();
        _emit(
          NetworkDiagnostic(
            'transport-fallback',
            transport: replacement.name,
            fallbackFrom: adapter.name,
          ),
        );
        _primary = replacement;
        _retired.add(adapter);
        adapter = replacement;
        hop--;
        continue;
      } on NetworkFailure {
        // A custom transport can deliver headers after the request was aborted.
        unawaited(
          pending.then<void>(_discard).onError((Object _, StackTrace _) {}),
        );
        rethrow;
      }
      if (!manual ||
          !request.followRedirects ||
          !const {301, 302, 303, 307, 308}.contains(response.statusCode)) {
        return (response, adapter);
      }
      final location = response.headers['location'];
      if (location == null) return (response, adapter);
      await _discard(response);
      if (hop >= request.maxRedirects) {
        throw const NetworkFailure(
          FailureKind.policy,
          'Redirect limit exceeded.',
        );
      }
      final uri = request.uri.resolve(location);
      _validateUri(uri);
      final crossOrigin = uri.origin != request.uri.origin;
      if (request.uri.scheme == 'https' && uri.scheme != 'https') {
        throw const NetworkFailure(
          FailureKind.policy,
          'HTTPS redirects cannot downgrade to HTTP.',
        );
      }
      final rewrite =
          (response.statusCode == 303 && request.method != 'HEAD') ||
          (const {301, 302}.contains(response.statusCode) &&
              request.method == 'POST');
      if (!rewrite && request.body?.isStreaming == true) {
        throw const NetworkFailure(
          FailureKind.policy,
          'Cannot replay a streaming request after redirect.',
        );
      }
      if (crossOrigin && request.body != null && !rewrite) {
        throw const NetworkFailure(
          FailureKind.policy,
          'Cannot forward a request body across origins.',
        );
      }
      final headers = crossOrigin ? <String, String>{} : {...request.headers};
      headers.remove('host');
      if (rewrite) {
        headers.remove('content-type');
        headers.remove('content-length');
        headers.remove('transfer-encoding');
      }
      request = NetworkRequest(
        rewrite ? 'GET' : request.method,
        uri,
        headers: headers,
        body: rewrite ? null : request.body,
        options: request.options,
        maxRedirects: request.maxRedirects,
        persistentConnection: request.persistentConnection,
      );
      adapter = _pick(request);
      if (crossOrigin) await changeOrigin(uri.origin);
    }
  }

  Future<void> _discard(NetworkStreamResponse response) async {
    if (response.cancel case final cancel?) {
      await cancel();
    } else {
      await response.stream.listen(null).cancel();
    }
  }

  NetworkStreamResponse _bind(
    NetworkStreamResponse response,
    RequestLifetime life,
    void Function(int bytes, bool failed) done, {
    required bool countBytes,
  }) {
    if (response is ManagedStreamResponse) {
      final cancel = response.cancel!;
      response.body.bind(
        (bytes, failed) {
          _streams.remove(cancel);
          done(bytes, failed);
        },
        countBytes: countBytes,
        failure: () => life.failure,
      );
      _streams.add(cancel);
      unawaited(life.abort.then<void>((_) => cancel()));
      return response;
    }
    StreamSubscription<List<int>>? upstream;
    var bytes = 0;
    var finished = false;
    late final StreamController<List<int>> controller;
    late final Future<void> Function() cancel;
    final cleanup = Completer<void>();
    Future<void> finish({bool failed = false, NetworkFailure? error}) async {
      if (finished) return cleanup.future;
      finished = true;
      try {
        if (upstream case final subscription?) {
          await subscription.cancel();
        } else {
          await _discard(response);
        }
      } catch (_) {
        _emit(const NetworkDiagnostic('stream-cleanup-error'));
      } finally {
        _streams.remove(cancel);
        done(bytes, failed);
        if (error != null) controller.addError(error);
        unawaited(controller.close());
        cleanup.complete();
      }
    }

    cancel = () => finish(failed: life.isStopped, error: life.failure);
    controller = StreamController<List<int>>(
      sync: true,
      onListen: () {
        if (finished) return;
        upstream = response.stream.listen(
          countBytes
              ? (chunk) {
                  bytes += chunk.length;
                  controller.add(chunk);
                }
              : controller.add,
          onError: (Object _, StackTrace _) {
            unawaited(
              finish(
                failed: true,
                error:
                    life.failure ??
                    const NetworkFailure(
                      FailureKind.transport,
                      'Response body failed.',
                    ),
              ),
            );
          },
          onDone: () => unawaited(finish()),
        );
      },
      onPause: () => upstream?.pause(),
      onResume: () => upstream?.resume(),
      onCancel: () async {
        await finish();
      },
    );
    _streams.add(cancel);
    unawaited(
      life.abort.then<void>((_) => finish(failed: true, error: life.failure)),
    );
    return response.withStream(controller.stream, cancel: cancel);
  }

  bool _checkBreaker(String origin) {
    final breaker = _breakers[origin];
    if (breaker == null || breaker.until == null) return false;
    if (DateTime.now().isBefore(breaker.until!) || breaker.probing) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'Origin circuit is open.',
      );
    }
    breaker.probing = true;
    return true;
  }

  void _observeBreaker(String origin, bool failed) {
    if (!circuitBreaker) return;
    if (!failed) {
      _breakers.remove(origin);
      return;
    }
    if (_breakers.length >= 512 && !_breakers.containsKey(origin)) {
      _breakers.remove(_breakers.keys.first);
    }
    final breaker = _breakers.putIfAbsent(origin, _Breaker.new);
    breaker.probing = false;
    if (++breaker.failures >= 5) {
      breaker.until = DateTime.now().add(const Duration(seconds: 30));
    }
  }

  Future<void> _backoff(
    RequestLifetime life,
    RetryPolicy policy,
    int attempt, [
    String? hint,
  ]) async {
    final seconds = int.tryParse(hint ?? '');
    final date = hint == null ? null : platform.parseHttpDate(hint);
    final requested = seconds == null
        ? date?.difference(DateTime.now())
        : Duration(seconds: seconds);
    final calculated = Duration(
      milliseconds:
          (policy.initialDelay.inMilliseconds *
                  pow(2, attempt) *
                  (.5 + Random().nextDouble()))
              .round(),
    );
    final wait = requested != null && requested > calculated
        ? requested
        : calculated;
    await life.delay(wait);
  }

  /// Prewarms a connection through an explicitly provided same-origin endpoint.
  Future<void> prewarm(Uri origin, Uri endpoint) async {
    _validateUri(origin);
    _validateUri(endpoint);
    if (origin.origin != endpoint.origin) {
      throw const NetworkFailure(
        FailureKind.policy,
        'The prewarm endpoint must be same-origin.',
      );
    }
    await request(
      NetworkRequest(
        'HEAD',
        endpoint,
        followRedirects: false,
        options: const RequestOptions(priority: RequestPriority.background),
      ),
    );
  }

  /// Replaces an earlier debounced call with this key.
  Future<NetworkResponse> debounce(
    String key,
    Duration delay,
    NetworkRequest request,
  ) async {
    final token = CancellationToken();
    _debounced[key]?.cancel();
    _debounced[key] = token;
    final life = _begin(request.options, extra: token);
    try {
      final elapsed = Stopwatch()..start();
      await life.delay(delay);
      return await _request(
        request.withOptions(
          request.options.withTimeout(
            request.options.timeout - elapsed.elapsed,
          ),
        ),
        extra: token,
      );
    } finally {
      _end(life);
      if (identical(_debounced[key], token)) _debounced.remove(key);
    }
  }

  /// Dispatches a dependency graph after validating all names and cycles.
  Future<Map<String, NetworkResponse>> runBatch(
    Map<String, NetworkTask> tasks,
  ) async {
    final visiting = <String>{};
    final checked = <String>{};
    void validate(String id) {
      if (checked.contains(id)) return;
      if (!visiting.add(id) || !tasks.containsKey(id)) {
        throw ArgumentError('Batch contains a missing dependency or cycle.');
      }
      tasks[id]!.dependsOn.forEach(validate);
      visiting.remove(id);
      checked.add(id);
    }

    tasks.keys.forEach(validate);
    final results = <String, Future<NetworkResponse>>{};
    for (final id in checked) {
      final task = tasks[id]!;
      results[id] =
          Future.wait(task.dependsOn.map((dependency) => results[dependency]!))
              .then((responses) {
                if (responses.any((response) => response.statusCode >= 400)) {
                  throw const NetworkFailure(
                    FailureKind.policy,
                    'A dependency failed.',
                  );
                }
                return request(task.request);
              });
    }
    final entries = await Future.wait(
      results.entries.map(
        (entry) async => MapEntry(entry.key, await entry.value),
      ),
    );
    return Map.fromEntries(entries);
  }

  /// Streams an upload with optional progress and an engine-side rate limit.
  Future<NetworkStreamResponse> upload(
    NetworkRequest request,
    Stream<List<int>> source, {
    int? length,
    int? bytesPerSecond,
    void Function(TransferProgress)? onProgress,
  }) => _stream(
    NetworkRequest(
      request.method,
      request.uri,
      headers: request.headers,
      options: request.options,
      followRedirects: request.followRedirects,
      maxRedirects: request.maxRedirects,
      persistentConnection: request.persistentConnection,
      body: NetworkBody.stream(
        meterTransfer(source, length, bytesPerSecond, onProgress),
        length: length,
      ),
    ),
    _transfers,
  );

  /// Downloads to a stream sink or seekable target with optional SHA-256 checking.
  Future<void> download({
    required Uri url,
    required DownloadTarget destination,
    RequestOptions options = const RequestOptions(),
    Map<String, String> headers = const {},
    bool resumable = false,
    String? sha256,
    int? bytesPerSecond,
    void Function(TransferProgress)? onProgress,
  }) => destination.exclusive(
    () => performDownload(
      url,
      destination,
      options,
      headers,
      (request) => _stream(request, _transfers),
      resumable,
      sha256,
      bytesPerSecond,
      onProgress,
    ),
  );

  /// Queues a low-priority download.
  Future<void> prefetch(Uri uri, DownloadTarget target) => download(
    url: uri,
    destination: target,
    options: const RequestOptions(priority: RequestPriority.background),
  );

  /// Opens a reconnecting server-sent event stream.
  Stream<SseEvent> subscribeSse(
    Uri uri, {
    Map<String, String> headers = const {},
    RequestOptions options = const RequestOptions(),
    int maxReconnects = 5,
  }) async* {
    _checkOpen();
    final cancellation = CancellationToken();
    final remove = options.cancellation?.listen(cancellation.cancel);
    _sseSessions.add(cancellation);
    try {
      yield* sseEvents(
        uri,
        headers,
        options.withCancellation(cancellation),
        maxReconnects,
        (request) => _stream(request, _realtime, realtime: true),
      );
    } finally {
      _sseSessions.remove(cancellation);
      remove?.call();
    }
  }

  /// Opens a reconnecting WebSocket session.
  SocketSession connectWebSocket(
    Uri uri, {
    Iterable<String>? protocols,
    int maxReconnects = 5,
    Duration? heartbeat,
    Object? heartbeatMessage,
  }) {
    _checkOpen();
    if (pinPolicy != null ||
        !const {'ws', 'wss'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw const NetworkFailure(
        FailureKind.policy,
        'WebSocket URL or security policy is unsupported.',
      );
    }
    if (maxReconnects < 0 ||
        (heartbeat != null &&
            (heartbeat <= Duration.zero || heartbeatMessage == null))) {
      throw ArgumentError(
        'Provide valid reconnect and heartbeat configuration.',
      );
    }
    final life = _begin(const RequestOptions(), unlimited: true);
    late final SocketSession session;
    session = SocketSession.start(
      uri,
      protocols,
      maxReconnects,
      heartbeat,
      heartbeatMessage,
      () => _realtime.reserve(
        '${uri.scheme}://${uri.authority}',
        RequestPriority.normal,
        life,
      ),
      () {
        life.stop(FailureKind.cancelled, 'WebSocket closed.');
        _end(life);
        _sockets.remove(session);
      },
    );
    _sockets.add(session);
    return session;
  }

  /// Cancels queued and active operations, then releases owned transports.
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _closed = true;
    for (final life in _active.toList()) {
      life.stop(FailureKind.closed, 'Network engine is closed.');
    }
    for (final (_, token) in _offlineActive.values.toList()) {
      token.cancel();
    }
    for (final cancellation in _sseSessions.toList()) {
      cancellation.cancel();
    }
    try {
      await Future.wait([
        if (_connectivity != null) _connectivity!.cancel(),
        ..._sockets.toList().map((session) => session.close()),
        ..._streams.toList().map((cancel) => cancel()),
        ..._refreshing.values.map((refresh) => refresh.work),
        _cacheWrites,
        _offlineOperations,
        ?_flush,
      ]);
    } finally {
      try {
        await _initializedCache?.close();
        if (_cacheUpdates case final updates?) unawaited(updates.close());
      } finally {
        await Future.wait(
          {
            _injected,
            _primary,
            _fallback,
            ..._retired,
          }.nonNulls.map((transport) => transport.close()),
        );
      }
    }
  }
}

MemoryNetworkStore? _memoryOnlyStore(NetworkStore? store) {
  if (store == null) return null;
  if (store is MemoryNetworkStore) return store;
  throw ArgumentError(
    'Wrap persistent storage in an explicit NetworkPersistence policy.',
  );
}

bool _sameBody(Uint8List first, Uint8List second) {
  if (identical(first, second)) return true;
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

Duration? _durationBetween(Duration? from, Duration? to) =>
    from == null || to == null ? null : to - from;

bool _transientStatus(int status) =>
    const {408, 429, 500, 502, 503, 504}.contains(status);

class _Breaker {
  int failures = 0;
  DateTime? until;
  bool probing = false;
}

class _CacheInvalidation {
  _CacheInvalidation(this.selection, this.generation);
  final CacheSelection selection;
  final int generation;
  Future<void>? pending;
  bool failed = false;
}

class _CacheRefresh {
  _CacheRefresh(this.key, this.request, this.lifetime);
  final String key;
  final NetworkRequest request;
  final RequestLifetime lifetime;
  late final Future<void> work;
}

class _SharedRequest {
  _SharedRequest(this.lifetime);
  final RequestLifetime lifetime;
  late Future<NetworkResponse> response;
  int subscribers = 0;
}

class _EngineClient extends http.BaseClient {
  _EngineClient(this.engine);
  final NetworkEngine engine;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = CancellationToken();
    if (request case http.Abortable(:final abortTrigger?)) {
      unawaited(abortTrigger.then<void>((_) => token.cancel()));
    }
    final stream = request.finalize();
    final body = switch (request) {
      http.Request(:final bodyBytes) when bodyBytes.isEmpty => null,
      http.Request(:final bodyBytes) => NetworkBody.bytes(bodyBytes),
      _ when request.contentLength == 0 => null,
      _ => NetworkBody.stream(stream, length: request.contentLength),
    };
    try {
      final response = await engine.send(
        NetworkRequest(
          request.method,
          request.url,
          headers: request.headers,
          body: body,
          options: RequestOptions(cancellation: token),
          followRedirects: request.followRedirects,
          maxRedirects: request.maxRedirects,
          persistentConnection: request.persistentConnection,
        ),
      );
      return http.StreamedResponse(
        response.stream.handleError((Object error) {
          throw _clientError(error, request.url);
        }),
        response.statusCode,
        headers: response.headers,
        contentLength: response.contentLength,
        reasonPhrase: response.reasonPhrase,
        request: request,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
      );
    } on NetworkFailure catch (error) {
      throw _clientError(error, request.url);
    }
  }

  Exception _clientError(Object error, Uri uri) =>
      error is NetworkFailure && error.kind == FailureKind.cancelled
      ? http.RequestAbortedException(uri)
      : http.ClientException(error.toString(), uri);

  @override
  void close() =>
      unawaited(engine.close().onError((Object _, StackTrace _) {}));
}
