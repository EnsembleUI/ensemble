import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'models.dart';
import 'persistence.dart';
import 'storage.dart';

part 'cache_disk.dart';

const _prefix = 'cache:';

String digest(Object? value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();

bool safeRead(NetworkRequest request) =>
    (request.method == 'GET' || request.method == 'HEAD') &&
    request.body == null;

/// Explicit identity customization. Policy changes require a new [version].
class CacheIdentityPolicy {
  CacheIdentityPolicy({
    required this.version,
    Iterable<String> ignoredHeaders = const [],
    Iterable<String> ignoredQueryParameters = const [],
    this.ignoreAuthorizationWithScope = false,
    this.additionalIdentity,
  }) : ignoredHeaders = Set.unmodifiable(
         ignoredHeaders.map((name) => name.toLowerCase()),
       ),
       ignoredQueryParameters = Set.unmodifiable(ignoredQueryParameters) {
    if (version.trim().isEmpty ||
        this.ignoredHeaders.any(_protectedCacheHeader) ||
        this.ignoredQueryParameters.any(
          (name) =>
              _protectedCacheHeader(name.toLowerCase()) ||
              const {
                'user',
                'account',
                'session',
                'sig',
                'policy',
              }.contains(name.toLowerCase()),
        )) {
      throw ArgumentError(
        'Specify a policy version and retain protected request headers.',
      );
    }
  }

  final String version;
  final Set<String> ignoredHeaders, ignoredQueryParameters;
  final bool ignoreAuthorizationWithScope;

  /// Adds an application-defined discriminator to mandatory identity fields.
  final String? Function(NetworkRequest)? additionalIdentity;

  static bool _protectedCacheHeader(String name) =>
      const {
        'authorization',
        'cookie',
        'host',
        'origin',
        'range',
        'referer',
        'user-agent',
        'cache-control',
        'idempotency-key',
      }.contains(name) ||
      const [
        'accept',
        'content-',
        'if-',
        'proxy-',
        'sec-',
        'auth',
        'cookie',
        'tenant',
        'signature',
        'token',
        'secret',
        'credential',
        'key',
      ].any((word) => name.contains(word));
}

/// A cache record summary without URLs, headers, tags, or response contents.
class CacheEntryInfo {
  const CacheEntryInfo(
    this.key,
    this.bodyBytes,
    this.createdAt, {
    required this.persistent,
  });
  final String key;
  final int bodyBytes;
  final DateTime createdAt;
  final bool persistent;
}

/// Counters and payload usage for the engine's cache.
class CacheStatistics {
  CacheStatistics._(
    Map<String, int> counters, {
    required this.memoryBytes,
    required this.memoryEntries,
    required this.persistentBytes,
    required this.persistentEntries,
  }) : counters = Map.unmodifiable(counters);

  final Map<String, int> counters;
  final int memoryBytes, memoryEntries, persistentBytes, persistentEntries;
  int get memoryHits => counters['memory-hit'] ?? 0;
  int get persistentHits => counters['persistent-hit'] ?? 0;
  int get misses => counters['miss'] ?? 0;
  int get requestsAvoided => counters['network-avoided'] ?? 0;
  int get bytesAvoided => counters['bytes-avoided'] ?? 0;
}

/// A sanitized notification that revalidation updated a cache entry.
class CacheUpdate {
  const CacheUpdate(this.key);
  final String key;
}

class _CacheMetrics {
  final counters = <String, int>{};
  int storageMaintenanceFailures = 0;
  void add(String name, [int value = 1]) =>
      counters.update(name, (count) => count + value, ifAbsent: () => value);
  void evicted(String reason) => add('evicted-$reason');
}

class CacheSelection {
  const CacheSelection.all() : this._();
  const CacheSelection.uri(String uri) : this._(uri: uri);
  const CacheSelection.key(String key) : this._(key: key);
  const CacheSelection.partition(String? partition)
    : this._(partition: partition, filterPartition: true);
  const CacheSelection.tags(Set<String> tags, String? partition)
    : this._(tags: tags, partition: partition, filterPartition: true);
  const CacheSelection._({
    this.key,
    this.uri,
    this.partition,
    this.tags,
    this.filterPartition = false,
  });
  final String? key, uri, partition;
  final Set<String>? tags;
  final bool filterPartition;
  bool covers(CacheSelection other) =>
      (key == null || key == other.key) &&
      (uri == null || uri == other.uri) &&
      (!filterPartition ||
          other.filterPartition && partition == other.partition) &&
      (tags == null || other.tags != null && tags!.containsAll(other.tags!));

  bool matches(String key, String uri, String? partition, List<String> tags) =>
      (this.key == null || this.key == key) &&
      (this.uri == null || this.uri == uri) &&
      (!filterPartition || this.partition == partition) &&
      (this.tags == null || tags.any(this.tags!.contains));
}

class HttpCache {
  HttpCache({
    required this.maxEntryBytes,
    required int memoryBytes,
    MemoryNetworkStore? sharedMemory,
    PersistentRecords? persistence,
    required PersistentCacheLimits limits,
    required void Function() onLegacyDiscarded,
    this.identity,
    required this.measureTimings,
  }) : _memory = sharedMemory == null
           ? (memoryBytes == 0 ? null : _MemoryCache(memoryBytes))
           : (_sharedCaches[sharedMemory] ??= _MemoryCache(
               sharedMemory.maxBytes,
             )) {
    _disk = persistence == null
        ? null
        : _DiskCache(persistence, limits, onLegacyDiscarded, _metrics);
  }

  static final _sharedCaches = Expando<_MemoryCache>();
  final _MemoryCache? _memory;
  late final _DiskCache? _disk;
  final _metrics = _CacheMetrics();
  final int maxEntryBytes;
  final CacheIdentityPolicy? identity;
  final bool measureTimings;

  static String requestKey(NetworkRequest request) => _key(request, null);
  String key(NetworkRequest request) => _key(request, identity, forCache: true);

  static String _key(
    NetworkRequest request,
    CacheIdentityPolicy? identity, {
    bool forCache = false,
  }) {
    final options = request.options;
    final headers = request.headers;
    final names = headers.keys.toList()..sort();
    final ignoreAuth =
        identity?.ignoreAuthorizationWithScope == true &&
        options.cachePartition?.isNotEmpty == true &&
        options.authorizationScope?.isNotEmpty == true;
    return '$_prefix${digest([
      request.method,
      _canonicalUri(request.uri, identity),
      options.cachePartition,
      options.authorizationScope,
      if (ignoreAuth) headers.containsKey('authorization'),
      identity?.version,
      for (final name in names)
        if (!(forCache && (name == 'cache-control' || name == 'pragma')) && identity?.ignoredHeaders.contains(name) != true && !(name == 'authorization' && ignoreAuth)) [name, headers[name]],
      if (options.cache case final policy? when policy.tags.isNotEmpty) (policy.tags.toSet().toList()..sort()),
      if (identity?.additionalIdentity case final resolver?) resolver(request),
    ])}';
  }

  static String _canonicalUri(Uri uri, CacheIdentityPolicy? identity) {
    final clean = uri.removeFragment();
    final ignored = identity?.ignoredQueryParameters;
    if (!clean.hasQuery || ignored == null || ignored.isEmpty) {
      return clean.toString();
    }
    // Preserve ordering, duplicates and original encoding for all retained pairs.
    final pairs = clean.query
        .split('&')
        .where((pair) {
          final name = pair.split('=').first;
          try {
            return !ignored.contains(Uri.decodeQueryComponent(name));
          } on FormatException {
            return true;
          }
        })
        .join('&');
    return pairs.isEmpty
        ? clean.removeFragment().toString().split('?').first
        : clean.replace(query: pairs).toString();
  }

  String canonicalUri(Uri uri) => _canonicalUri(uri, identity);

  static bool eligible(
    NetworkRequest request, {
    required bool ambientCredentials,
  }) {
    if (!safeRead(request) ||
        request.options.cache == null ||
        request.options.cache!.strategy == CacheStrategy.networkOnly ||
        request.options.pins != null ||
        request.headers.containsKey('range') ||
        request.headers.keys.any((key) => key.startsWith('if-'))) {
      return false;
    }
    final directives = cacheDirectives(request.headers['cache-control']);
    if (directives.containsKey('no-store')) return false;
    return request.options.cachePartition?.isNotEmpty == true ||
        !ambientCredentials &&
            !request.headers.keys.any(
              const {'authorization', 'cookie', 'proxy-authorization'}.contains,
            );
  }

  FutureOr<CacheRecord?> lookup(String key, NetworkRequest request) {
    final watch = measureTimings ? (Stopwatch()..start()) : null;
    final hit = _memory?.read(key);
    if (hit != null && hit.matches(request)) {
      stat('memory-hit');
      _time('lookup', watch);
      return hit;
    }
    final disk = _disk;
    if (disk == null ||
        (request.options.cachePartition != null &&
            !disk.store.settings.allowSensitiveData)) {
      _time('lookup', watch);
      return null;
    }
    return disk.lookup(key).then((record) {
      _time('lookup', watch);
      if (record != null && record.matches(request)) {
        stat('persistent-hit');
        return record;
      }
      return null;
    });
  }

  void stat(String name, [int value = 1]) => _metrics.add(name, value);
  void avoided(
    CacheRecord record, {
    bool stale = false,
    bool networkAvoided = true,
  }) {
    if (stale) stat('stale-served');
    if (networkAvoided) {
      stat('network-avoided');
      stat('bytes-avoided', record.response.bytes.length);
    }
  }

  void _time(String kind, Stopwatch? watch) {
    if (watch == null) return;
    stat('$kind-count');
    stat('$kind-us', watch.elapsedMicroseconds);
  }

  void promote(String key, CacheRecord record) =>
      _memory?.promote(key, record, _metrics);

  bool _cacheable(NetworkRequest request, NetworkResponse response) {
    final directives = cacheDirectives(response.headers['cache-control']);
    return response.statusCode == 200 &&
        response.bytes.length <= maxEntryBytes &&
        !directives.containsKey('no-store') &&
        !(directives.containsKey('private') &&
            request.options.cachePartition == null) &&
        !response.headers.containsKey('set-cookie') &&
        !(response.headers['vary']
                ?.split(',')
                .any((name) => name.trim() == '*') ??
            false);
  }

  bool _varyNeedsCheck(String name) =>
      name.isNotEmpty &&
      (name == 'cache-control' ||
          name == 'pragma' ||
          (name == 'authorization' &&
              identity?.ignoreAuthorizationWithScope == true) ||
          identity?.ignoredHeaders.contains(name) == true);

  Future<bool> save(
    String key,
    NetworkRequest request,
    NetworkResponse response,
  ) async {
    final watch = measureTimings ? (Stopwatch()..start()) : null;
    try {
      final disk = _disk;
      final partition = request.options.cachePartition;
      final useDisk =
          disk != null &&
          (partition == null || disk.store.settings.allowSensitiveData);
      if (!_cacheable(request, response)) {
        _memory?.remove(key);
        if (useDisk) await disk.remove(key);
        return false;
      }
      final vary = <String, String>{
        for (final name in (response.headers['vary'] ?? '').toLowerCase().split(
          ',',
        ))
          if (_varyNeedsCheck(name.trim()))
            name.trim(): digest(request.headers[name.trim()]),
      };
      final record = CacheRecord(
        cachedResponse(response),
        DateTime.now().toUtc(),
        canonicalUri(request.uri),
        partition,
        List.unmodifiable(request.options.cache!.tags),
        vary,
      );
      // Drop an old L1 representation before attempting its durable update.
      _memory?.remove(key);
      final stored = useDisk && await disk.save(key, record);
      final retained = _memory?.write(key, record, _metrics) ?? false;
      return stored || retained;
    } finally {
      _time('write', watch);
    }
  }

  Future<void> invalidate(CacheSelection selection) async {
    _memory?.invalidate(selection);
    await _disk?.invalidate(selection);
  }

  Future<int> cleanup(int maxEntries) async =>
      await _disk?.cleanup(maxEntries) ?? 0;

  Future<int> reencrypt() {
    final disk = _disk;
    if (disk == null) {
      throw const NetworkFailure(
        FailureKind.policy,
        'No persistent cache is configured.',
      );
    }
    return disk.reencrypt();
  }

  Future<List<CacheEntryInfo>> inspect() async =>
      List.unmodifiable([...?_memory?.inspect(), ...?(await _disk?.inspect())]);

  Future<CacheStatistics> statistics() async {
    final usage = await _disk?.usage();
    return CacheStatistics._(
      {
        ..._metrics.counters,
        'maintenance-failures': _metrics.storageMaintenanceFailures,
      },
      memoryBytes: _memory?._bytes ?? 0,
      memoryEntries: _memory?._entries.length ?? 0,
      persistentBytes: usage?.$1 ?? 0,
      persistentEntries: usage?.$2 ?? 0,
    );
  }

  void resetStatistics() {
    _metrics.counters.clear();
    _metrics.storageMaintenanceFailures = 0;
  }

  Future<void> close() async => _disk?.close();
}

class _MemoryCache {
  _MemoryCache(this.limit);
  final int limit;
  final _entries = <String, (CacheRecord, int)>{};
  int _bytes = 0;

  CacheRecord? read(String key) {
    final entry = _entries.remove(key);
    if (entry == null) return null;
    _entries[key] = entry;
    return entry.$1;
  }

  void promote(String key, CacheRecord record, _CacheMetrics metrics) {
    if (!_entries.containsKey(key)) write(key, record, metrics);
  }

  bool write(String key, CacheRecord record, _CacheMetrics metrics) {
    remove(key);
    final size = record.memoryBytes + key.length * 2;
    if (size > limit) return false;
    while (_bytes + size > limit) {
      remove(_entries.keys.first);
      metrics.evicted('memory-lru');
    }
    _entries[key] = (record, size);
    _bytes += size;
    return true;
  }

  void remove(String key) => _bytes -= _entries.remove(key)?.$2 ?? 0;

  void invalidate(CacheSelection selection) {
    _entries.removeWhere((key, value) {
      final (record, bytes) = value;
      if (!selection.matches(key, record.uri, record.partition, record.tags)) {
        return false;
      }
      _bytes -= bytes;
      return true;
    });
  }

  Iterable<CacheEntryInfo> inspect() sync* {
    for (final entry in _entries.entries) {
      final record = entry.value.$1;
      yield CacheEntryInfo(
        entry.key,
        record.response.bytes.length,
        record.created,
        persistent: false,
      );
    }
  }
}

class CacheRecord {
  CacheRecord(
    this.response,
    this.created,
    this.uri,
    this.partition,
    this.tags,
    this.vary,
  );
  final NetworkResponse response;
  final DateTime created;
  final String uri;
  final String? partition;
  final List<String> tags;
  final Map<String, String> vary;
  late final Map<String, String?> directives = cacheDirectives(
    response.headers['cache-control'],
  );

  int get memoryBytes =>
      response.bytes.length +
      192 +
      (uri.length +
              (partition?.length ?? 0) +
              (response.protocol?.length ?? 0)) *
          2 +
      tags.fold<int>(0, (size, tag) => size + 16 + tag.length * 2) +
      vary.entries.fold<int>(
        0,
        (size, field) =>
            size + 64 + (field.key.length + field.value.length) * 2,
      ) +
      response.headers.entries.fold<int>(
        0,
        (size, field) =>
            size + 64 + (field.key.length + field.value.length) * 2,
      );

  bool matches(NetworkRequest request) =>
      vary.isEmpty ||
      vary.entries.every(
        (entry) => entry.value == digest(request.headers[entry.key]),
      );

  CacheRecord asCached() => CacheRecord(
    cachedResponse(response),
    created,
    uri,
    partition,
    tags,
    vary,
  );

  Duration age(DateTime? Function(String) parseDate) {
    final date = parseDate(response.headers['date'] ?? '') ?? created;
    final apparent = created.difference(date);
    final ageSeconds = int.tryParse(response.headers['age'] ?? '') ?? 0;
    final reported = Duration(seconds: min(ageSeconds, 2147483647));
    final ageAtReceipt = apparent > reported ? apparent : reported;
    return DateTime.now().toUtc().difference(created) + ageAtReceipt;
  }

  Duration freshness(CachePolicy policy, DateTime? Function(String) parseDate) {
    final maxAge = int.tryParse(directives['max-age'] ?? '');
    final expires = parseDate(response.headers['expires'] ?? '');
    final date = parseDate(response.headers['date'] ?? '') ?? created;
    final server = maxAge != null
        ? Duration(seconds: maxAge)
        : expires?.difference(date);
    final cap = policy.ttl;
    if (server == null) return cap ?? Duration.zero;
    return cap != null && cap < server ? cap : server;
  }

  Duration staleWindow(CachePolicy policy, {bool onError = false}) {
    if (directives.containsKey('must-revalidate') ||
        directives.containsKey('no-cache')) {
      return Duration.zero;
    }
    final server = int.tryParse(
      directives[onError ? 'stale-if-error' : 'stale-while-revalidate'] ?? '',
    );
    return server != null && Duration(seconds: server) < policy.staleFor
        ? Duration(seconds: server)
        : policy.staleFor;
  }

  Map<String, String> validators() => {
    'if-none-match': ?response.headers['etag'],
    'if-modified-since': ?response.headers['last-modified'],
  };
}

Map<String, String?> cacheDirectives(String? value) => {
  for (final directive in (value ?? '').split(','))
    if (directive.trim().isNotEmpty)
      directive.split('=').first.trim().toLowerCase(): directive.contains('=')
          ? directive
                .substring(directive.indexOf('=') + 1)
                .trim()
                .replaceAll('"', '')
          : null,
};
