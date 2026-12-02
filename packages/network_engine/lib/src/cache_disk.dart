part of 'cache.dart';

/// Admission, eviction, and physical retention for the persistent cache.
class PersistentCacheLimits {
  const PersistentCacheLimits({
    this.maxBytes = 64 * 1024 * 1024,
    this.maxEntries = 2048,
    this.maxEntryBytes = 1024 * 1024,
    this.maxPartitionBytes,
    this.partitionQuotas = const {},
    this.retention = const Duration(days: 7),
  });
  final int maxBytes, maxEntries, maxEntryBytes;
  final int? maxPartitionBytes;
  final Map<String, int> partitionQuotas;
  final Duration retention;
}

class _DiskCache {
  _DiskCache(this.store, this.limits, this.onLegacyDiscarded, this.metrics)
    : _partitionQuotas = Map.unmodifiable(limits.partitionQuotas) {
    if (limits.maxBytes < 1 ||
        limits.maxEntries < 1 ||
        limits.maxEntryBytes < 1 ||
        (limits.maxPartitionBytes ?? 1) < 1 ||
        _partitionQuotas.values.any((bytes) => bytes < 1) ||
        limits.retention <= Duration.zero) {
      throw ArgumentError('Persistent cache limits must be positive.');
    }
  }

  final PersistentRecords store;
  final PersistentCacheLimits limits;
  final Map<String, int> _partitionQuotas;
  int? _quota(String? partition) =>
      _partitionQuotas[partition] ?? limits.maxPartitionBytes;
  final void Function() onLegacyDiscarded;
  final _CacheMetrics metrics;
  final _entries = <String, _DiskEntry>{};
  final _dirty = <String>{};
  Future<void>? _tail;
  Timer? _maintenance;
  DateTime? _maintenanceDue;
  bool _ready = false, _closed = false;
  int _bytes = 0, _touchClock = 0;

  Future<T> _run<T>(Future<T> Function() operation, {bool initialize = true}) {
    final pending = (_tail ?? Future<void>.value()).then((_) async {
      if (initialize && !_ready) await _load();
      return operation();
    });
    _tail = pending.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return pending;
  }

  Future<void> _load() async {
    final inventory = await store.cacheInventory();
    if (inventory.discarded != 0) onLegacyDiscarded();
    final entries = <_DiskEntry>[];
    final bodyIds = inventory.bodies;
    for (final key in inventory.entries) {
      final data = await store.readBytes(key);
      if (data == null) continue;
      try {
        final entry = _DiskEntry.decode(key, data);
        if (bodyIds.remove(entry.body)) {
          entries.add(entry);
        } else {
          store.onRejected();
          await store.remove(key);
        }
      } on FormatException {
        store.onRejected();
        await store.remove(key);
      } on TypeError {
        store.onRejected();
        await store.remove(key);
      } on ArgumentError {
        store.onRejected();
        await store.remove(key);
      }
    }
    for (final orphan in bodyIds) {
      await store.remove(orphan);
    }
    entries.sort((a, b) => a.touched.compareTo(b.touched));
    _entries.clear();
    _bytes = 0;
    _touchClock = 0;
    for (final entry in entries) {
      _entries[entry.key] = entry;
      _bytes += entry.size;
      _touchClock = max(_touchClock, entry.touched);
    }
    for (final entry
        in _entries.values
            .where((entry) => entry.bodyBytes > limits.maxEntryBytes)
            .toList()) {
      await _remove(entry, 'entry-limit');
    }
    await _expire(_entries.length);
    await _trim(maxRemovals: _entries.length);
    _ready = true;
    if (_entries.isNotEmpty) _scheduleExpiry();
  }

  bool _expired(_DiskEntry entry, int now) =>
      now - entry.created >= limits.retention.inMilliseconds;

  Future<CacheRecord?> lookup(String key) => _run(() async {
    final id = 'entry:${await store.cacheKey(key)}';
    final entry = _entries[id];
    if (entry == null) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_expired(entry, now)) {
      _scheduleMaintenance();
      return null;
    }
    final body = await store.readBytes(entry.body);
    if (body == null || body.length != entry.bodyBytes) {
      if (body != null) store.onRejected();
      await _remove(entry, 'corrupt');
      return null;
    }
    entry.touched = _touch(now);
    _entries.remove(id);
    _entries[id] = entry;
    _dirty.add(id);
    _scheduleMaintenance();
    return CacheRecord(
      ownedResponse(
        200,
        body,
        entry.headers,
        entry.protocol,
        immutableHeaders: true,
      ),
      DateTime.fromMillisecondsSinceEpoch(entry.created, isUtc: true),
      entry.uri,
      entry.partition,
      entry.tags,
      entry.vary,
    ).asCached();
  });

  int _touch(int now) => _touchClock = max(now, _touchClock + 1);

  Future<bool> save(String logicalKey, CacheRecord record) => _run(() async {
    final key = 'entry:${await store.cacheKey(logicalKey)}';
    final old = _entries[key];
    final bodyBytes = record.response.bytes.length;
    if (bodyBytes > limits.maxEntryBytes) {
      if (old != null) await _remove(old);
      return false;
    }
    final nonce = Random.secure();
    final entry = _DiskEntry(
      key,
      logicalKey,
      'body:${base64UrlEncode(List.generate(24, (_) => nonce.nextInt(256)))}',
      record.created.millisecondsSinceEpoch,
      _touch(DateTime.now().millisecondsSinceEpoch),
      bodyBytes,
      0,
      record.uri,
      record.partition,
      record.tags,
      record.vary,
      record.response.headers,
      record.response.protocol,
    );
    // Use a fixed-width accounting field, so its presence doesn't change size.
    final sample = entry.encode();
    entry.size =
        store.storedBytes(bodyBytes) + store.storedBytes(sample.length);
    final partitionLimit = _quota(entry.partition);
    if (entry.size > limits.maxBytes ||
        (partitionLimit != null && entry.size > partitionLimit)) {
      if (old != null) await _remove(old);
      return false;
    }
    await _trim(newEntry: entry, replacing: old, maxRemovals: _entries.length);
    Future<void> commit() async {
      await store.writeBytes(entry.body, record.response.bytes);
      await store.writeBytes(key, entry.encode());
    }

    try {
      await commit();
    } catch (error) {
      await store.remove(entry.body);
      if (error is NetworkFailure) rethrow;
      // Free a bounded amount of space and try once. The old metadata
      // still points to its original body until the new record commits.
      final victims = _entries.values
          .where((entry) => entry != old)
          .take(8)
          .toList();
      if (victims.isEmpty) rethrow;
      for (final victim in victims) {
        await _remove(victim, 'storage-pressure');
      }
      try {
        await commit();
      } catch (_) {
        await store.remove(entry.body);
        rethrow;
      }
    }
    _entries.remove(key);
    _entries[key] = entry;
    _dirty.remove(key);
    _bytes += entry.size - (old?.size ?? 0);
    if (old != null) await store.remove(old.body);
    _scheduleMaintenance();
    return true;
  });

  Future<void> _trim({
    _DiskEntry? newEntry,
    _DiskEntry? replacing,
    required int maxRemovals,
  }) async {
    if (limits.maxPartitionBytes != null || _partitionQuotas.isNotEmpty) {
      final usages = <String?, int>{};
      for (final item in _entries.values) {
        if (item != replacing) {
          usages.update(
            item.partition,
            (bytes) => bytes + item.size,
            ifAbsent: () => item.size,
          );
        }
      }
      if (newEntry != null) {
        usages.update(
          newEntry.partition,
          (bytes) => bytes + newEntry.size,
          ifAbsent: () => newEntry.size,
        );
      }
      for (final item in _entries.values.toList()) {
        if (maxRemovals == 0) break;
        final partitionLimit = _quota(item.partition);
        if (partitionLimit == null ||
            item == replacing ||
            (usages[item.partition] ?? 0) <= partitionLimit) {
          continue;
        }
        usages[item.partition] = usages[item.partition]! - item.size;
        maxRemovals--;
        await _remove(item, 'partition-quota');
      }
    }
    while (maxRemovals > 0 &&
        (_bytes + (newEntry?.size ?? 0) - (replacing?.size ?? 0) >
                limits.maxBytes ||
            _entries.length + (newEntry == null || replacing != null ? 0 : 1) >
                limits.maxEntries)) {
      final victim = _entries.values.firstWhere((entry) => entry != replacing);
      await _remove(victim, 'persistent-lru');
      maxRemovals--;
    }
  }

  Future<void> _remove(_DiskEntry entry, [String? reason]) async {
    await store.remove(entry.key);
    _entries.remove(entry.key);
    _dirty.remove(entry.key);
    _bytes -= entry.size;
    if (reason != null) metrics.evicted(reason);
    await store.remove(entry.body);
  }

  Future<void> remove(String key) => _run(() async {
    final id = 'entry:${await store.cacheKey(key)}';
    if (_entries[id] case final found?) await _remove(found);
  });

  Future<void> invalidate(CacheSelection selection) => _run(() async {
    if (!_ready) {
      try {
        await _load();
      } on NetworkFailure catch (error) {
        if (error.kind != FailureKind.policy) rethrow;
        // The namespace cannot be attributed without the keys. Purging it
        // prevents recovered keys from resurrecting invalidated sessions.
        for (final key in await store.keys('')) {
          await store.remove(key);
        }
        _entries.clear();
        _dirty.clear();
        _bytes = 0;
        _ready = true;
        return;
      }
    }
    final targets = selection.key == null
        ? _entries.values
              .where(
                (entry) => selection.matches(
                  entry.logicalKey,
                  entry.uri,
                  entry.partition,
                  entry.tags,
                ),
              )
              .toList()
        : [_entries['entry:${await store.cacheKey(selection.key!)}']].nonNulls
              .toList();
    for (final entry in targets) {
      await _remove(entry);
    }
  }, initialize: false);

  Future<int> _expire(int limit) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final expired = _entries.values
        .where((entry) => _expired(entry, now))
        .take(limit)
        .toList();
    for (final entry in expired) {
      await _remove(entry, 'retention');
    }
    return expired.length;
  }

  Future<int> cleanup(int limit) => _run(() async {
    final count = await _expire(limit);
    await _flushTouches(limit);
    return count;
  });

  void _scheduleMaintenance([Duration delay = const Duration(seconds: 5)]) {
    if (_closed) return;
    final due = DateTime.now().add(delay);
    if (_maintenanceDue case final pending? when !due.isBefore(pending)) return;
    _maintenance?.cancel();
    _maintenanceDue = due;
    _maintenance = Timer(delay, () {
      _maintenance = null;
      _maintenanceDue = null;
      unawaited(
        cleanup(32).then<void>(
          (removed) {
            if (_dirty.isNotEmpty || removed == 32) {
              _scheduleMaintenance();
            } else {
              _scheduleExpiry();
            }
          },
          onError: (Object _, StackTrace _) {
            metrics.storageMaintenanceFailures++;
          },
        ),
      );
    });
  }

  void _scheduleExpiry() {
    if (_entries.isEmpty || _closed) return;
    final firstExpiry =
        _entries.values.map((entry) => entry.created).reduce(min) +
        limits.retention.inMilliseconds;
    final wait = firstExpiry - DateTime.now().millisecondsSinceEpoch;
    _scheduleMaintenance(Duration(milliseconds: min(86400000, max(100, wait))));
  }

  Future<void> _flushTouches(int limit) async {
    for (final key in _dirty.take(limit).toList()) {
      if (_entries[key] case final entry?) {
        await store.writeBytes(key, entry.encode());
      }
      _dirty.remove(key);
    }
  }

  Future<int> reencrypt() => _run(() async {
    if (!store.settings.isEncrypted) {
      throw const NetworkFailure(
        FailureKind.policy,
        'Key rotation requires encrypted persistence.',
      );
    }
    var rewritten = 0;
    for (final entry in _entries.values) {
      final body = await store.readBytes(entry.body);
      if (body == null || body.length != entry.bodyBytes) {
        throw const NetworkFailure(
          FailureKind.integrity,
          'A cache body is unavailable during rotation.',
        );
      }
      await store.writeBytes(entry.body, body);
      await store.writeBytes(entry.key, entry.encode());
      rewritten++;
    }
    return rewritten;
  });

  Future<List<CacheEntryInfo>> inspect() => _run(
    () async => [
      for (final entry in _entries.values)
        CacheEntryInfo(
          entry.logicalKey,
          entry.bodyBytes,
          DateTime.fromMillisecondsSinceEpoch(entry.created, isUtc: true),
          persistent: true,
        ),
    ],
  );

  Future<(int, int)> usage() => _run(() async => (_bytes, _entries.length));

  Future<void> close() async {
    _closed = true;
    _maintenance?.cancel();
    await _tail;
    if (_ready && _dirty.isNotEmpty) {
      try {
        await _run(() => _flushTouches(_dirty.length));
      } catch (_) {
        // LRU recency writeback is best-effort during shutdown.
        metrics.storageMaintenanceFailures++;
      }
    }
  }
}

class _DiskEntry {
  _DiskEntry(
    this.key,
    this.logicalKey,
    this.body,
    this.created,
    this.touched,
    this.bodyBytes,
    this.size,
    this.uri,
    this.partition,
    this.tags,
    this.vary,
    this.headers,
    this.protocol,
  );

  final String key, logicalKey, body, uri;
  final String? partition, protocol;
  final int created, bodyBytes;
  int touched, size;
  final List<String> tags;
  final Map<String, String> vary, headers;

  factory _DiskEntry.decode(String key, Uint8List bytes) {
    if (bytes.length < 22 || bytes.length > 1024 * 1024 || bytes[0] != 1) {
      throw const FormatException();
    }
    final fields = ByteData.sublistView(bytes);
    final values =
        jsonDecode(utf8.decode(Uint8List.sublistView(bytes, 21))) as List;
    final logicalKey = values[0] as String;
    final body = values[1] as String;
    final size = fields.getUint32(17);
    final bodyBytes = fields.getUint32(13);
    if (!logicalKey.startsWith('cache:') ||
        !body.startsWith('body:') ||
        size < bodyBytes ||
        size == 0) {
      throw const FormatException();
    }
    return _DiskEntry(
      key,
      logicalKey,
      body,
      fields.getUint32(1) * 1000 + fields.getUint16(5),
      fields.getUint32(7) * 1000 + fields.getUint16(11),
      bodyBytes,
      size,
      values[2] as String,
      values[3] as String?,
      List<String>.from(values[4] as List),
      Map<String, String>.unmodifiable(
        Map<String, String>.from(values[5] as Map),
      ),
      Map<String, String>.unmodifiable(
        Map<String, String>.from(values[6] as Map),
      ),
      values[7] as String?,
    );
  }

  Uint8List encode() {
    final metadata = utf8.encode(
      jsonEncode([
        logicalKey,
        body,
        uri,
        partition,
        tags,
        vary,
        headers,
        protocol,
      ]),
    );
    if (metadata.length > 1024 * 1024 - 21) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'Persistent cache metadata exceeds its size limit.',
      );
    }
    final bytes = Uint8List(21 + metadata.length);
    ByteData.sublistView(bytes)
      ..setUint8(0, 1)
      ..setUint32(1, created ~/ 1000)
      ..setUint16(5, created % 1000)
      ..setUint32(7, touched ~/ 1000)
      ..setUint16(11, touched % 1000)
      ..setUint32(13, bodyBytes)
      ..setUint32(17, size);
    bytes.setRange(21, bytes.length, metadata);
    return bytes;
  }
}
