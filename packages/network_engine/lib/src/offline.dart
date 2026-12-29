part of 'engine.dart';

const _offlinePrefix = 'offline:';

/// Explicit enqueue and replay of bounded, application-owned offline requests.
extension OfflineNetworkEngine on NetworkEngine {
  NetworkStore get _offlineStorage =>
      _offline ??
      (throw const NetworkFailure(
        FailureKind.policy,
        'Configure persistent offline storage first.',
      ));

  Future<T> _offlineExclusive<T>(Future<T> Function() operation) {
    final result = _offlineOperations.then((_) => operation());
    _offlineOperations = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  /// Stores an operation for later replay. Authentication comes from interceptors.
  Future<String> enqueueOffline(
    NetworkRequest request, {
    String? idempotencyKey,
    bool serverDeduplicates = false,
  }) async {
    _checkOpen();
    _validateUri(request.uri);
    final read = safeRead(request);
    if (!read &&
        (!serverDeduplicates ||
            idempotencyKey == null ||
            idempotencyKey.trim().isEmpty)) {
      throw const NetworkFailure(
        FailureKind.policy,
        'Offline writes require server deduplication and an idempotency key.',
      );
    }
    if (request.body?.isStreaming == true ||
        (request.body?.length ?? 0) > offlineBodyLimit ||
        request.options.pins != null ||
        request.options.timeout.inMilliseconds < 1 ||
        request.headers.keys.any(
          const {
            'authorization',
            'cookie',
            'proxy-authorization',
            'idempotency-key',
          }.contains,
        )) {
      throw const NetworkFailure(
        FailureKind.policy,
        'The request cannot be persisted safely.',
      );
    }
    final store = _offlineStorage;
    final epoch = _offlineSessionEpoch;
    return _offlineExclusive(() async {
      _checkOpen();
      if (epoch != _offlineSessionEpoch ||
          _closedSessions.contains(request.options.cachePartition)) {
        throw const NetworkFailure(
          FailureKind.cancelled,
          'An offline session was cleared.',
        );
      }

      final existing = await store.keys(_offlinePrefix);
      if (existing.length >= offlineLimit) {
        throw const NetworkFailure(
          FailureKind.capacity,
          'Offline queue is full.',
        );
      }
      final random = Random.secure();
      final created = DateTime.now().toUtc();
      String id;
      do {
        id = base64UrlEncode(List.generate(24, (_) => random.nextInt(256)));
      } while (existing.contains('$_offlinePrefix$id'));
      final record = jsonEncode({
        'method': request.method,
        'uri': request.uri.toString(),
        'created': created.toIso8601String(),
        'partition': request.options.cachePartition,
        'headers': request.headers,
        'body': request.body?.bytes == null
            ? null
            : base64Encode(request.body!.bytes!),
        'idempotencyKey': idempotencyKey,
        'priority': request.options.priority.index,
        'timeout': request.options.timeout.inMilliseconds,
        'follow': request.followRedirects,
        'maxRedirects': request.maxRedirects,
        'persistent': request.persistentConnection,
      });
      if (utf8.encode(record).length >
          ((offlineBodyLimit + 2) ~/ 3 * 4) + 16384) {
        throw const NetworkFailure(
          FailureKind.capacity,
          'Offline request metadata exceeds the queue record limit.',
        );
      }
      await store.write('$_offlinePrefix$id', record);
      return id;
    });
  }

  /// Lists queued records in replay order.
  Future<List<OfflineOperation>> inspectOffline() {
    _checkOpen();
    return _inspectOffline();
  }

  Future<List<OfflineOperation>> _inspectOffline({
    bool requireKeys = false,
  }) async {
    final store = _offlineStorage;
    final keys = await store.keys(_offlinePrefix);
    final items = <OfflineOperation>[];
    for (final key in keys) {
      final record = await _offlineRecord(store, key, requireKey: requireKeys);
      if (record == null) continue;
      items.add(
        OfflineOperation(
          key.substring(_offlinePrefix.length),
          record['method'] as String,
          Uri.parse(record['uri'] as String),
          DateTime.parse(record['created'] as String),
          partition: record['partition'] as String?,
        ),
      );
    }
    return items..sort((left, right) {
      final time = left.createdAt.compareTo(right.createdAt);
      return time == 0 ? left.id.compareTo(right.id) : time;
    });
  }

  /// Removes a queued record and cancels an in-progress replay when possible.
  Future<void> cancelOffline(String id) {
    _checkOpen();
    _offlineActive[id]?.$2.cancel();
    return _offlineExclusive(
      () => _offlineStorage.remove('$_offlinePrefix$id'),
    );
  }

  /// Replays persisted records serially. Concurrent callers share the same flush.
  Future<List<OfflineResult>> flushOffline() {
    _checkOpen();
    return _flush ??= _flushOffline().whenComplete(() => _flush = null);
  }

  /// Re-encrypts the existing queue using the provider's current key.
  Future<int> reencryptOffline() {
    _checkOpen();
    final store = _offlineStorage;
    if (store is! PersistentRecords) {
      throw const NetworkFailure(
        FailureKind.policy,
        'No persistent offline storage is configured.',
      );
    }
    return _offlineExclusive(store.rewrite);
  }

  /// Counts legacy plaintext entries that the encrypted queue will never replay.
  Future<int> countLegacyOffline() async {
    _checkOpen();
    final store = _offlineStorage;
    return store is PersistentRecords
        ? (await store.legacyKeys(_offlinePrefix)).length
        : 0;
  }

  /// Discards old, unauthenticated offline operations. Re-enqueue operations
  /// from an authoritative source when they are still needed.
  Future<int> discardLegacyOffline() {
    _checkOpen();
    final store = _offlineStorage;
    return _offlineExclusive(
      () => store is PersistentRecords
          ? store.discardLegacy(_offlinePrefix)
          : Future.value(0),
    );
  }

  Future<void> _clearOfflinePartition(String partition) {
    _offlineSessionEpoch++;
    for (final (scope, token) in _offlineActive.values) {
      if (scope == partition) token.cancel();
    }
    final store = _offlineStorage;
    return _offlineExclusive(() async {
      // Legacy plaintext records lack reliable partition information.
      if (store is PersistentRecords) await store.discardLegacy(_offlinePrefix);
      for (final key in await store.keys(_offlinePrefix)) {
        final record = await _offlineRecord(store, key, purgeUnreadable: true);
        if (record != null && record['partition'] == partition) {
          await store.remove(key);
        }
      }
    });
  }

  Future<Map<String, dynamic>?> _offlineRecord(
    NetworkStore store,
    String key, {
    bool purgeUnreadable = false,
    bool requireKey = false,
  }) async {
    final String? raw;
    try {
      raw = await store.read(key);
    } on NetworkFailure catch (error) {
      if (error.kind != FailureKind.policy) rethrow;
      _emit(const NetworkDiagnostic('offline-storage-key-unavailable'));
      if (requireKey) rethrow;
      if (purgeUnreadable) await store.remove(key);
      return null;
    }
    if (raw == null) return null;
    try {
      final record = jsonDecode(raw) as Map<String, dynamic>;
      final method = record['method'] as String;
      _validateUri(Uri.parse(record['uri'] as String));
      DateTime.parse(record['created'] as String);
      Map<String, String>.from(record['headers'] as Map);
      final body = record['body'] as String?;
      final idempotencyKey = record['idempotencyKey'] as String?;
      final priority = record['priority'] as int;
      final timeout = record['timeout'] as int;
      if (method.isEmpty ||
          ((body != null || method != 'GET' && method != 'HEAD') &&
              (idempotencyKey == null || idempotencyKey.isEmpty)) ||
          (body != null && base64Decode(body).length > offlineBodyLimit) ||
          priority < 0 ||
          priority >= RequestPriority.values.length ||
          timeout <= 0 ||
          record['maxRedirects'] is! int ||
          record['follow'] is! bool ||
          record['persistent'] is! bool ||
          (record['partition'] != null && record['partition'] is! String)) {
        throw const FormatException();
      }
      return record;
    } on FormatException {
      // Invalid metadata is treated like an authentication failure.
    } on TypeError {
      // A mismatched schema is also corrupt.
    } on NetworkFailure {
      // Recorded URL violates the network policy.
    }
    if (store is PersistentRecords) {
      await store.reject(key, expected: raw);
    } else {
      _emit(const NetworkDiagnostic('offline-record-rejected'));
      if (await store.read(key) == raw) await store.remove(key);
    }
    return null;
  }

  Future<List<OfflineResult>> _flushOffline() async {
    final store = _offlineStorage;
    final results = <OfflineResult>[];
    final epoch = _offlineSessionEpoch;
    for (final item in await _inspectOffline(requireKeys: true)) {
      if (_closed || epoch != _offlineSessionEpoch) break;
      final token = CancellationToken();
      _offlineActive[item.id] = (item.partition, token);
      final key = '$_offlinePrefix${item.id}';
      try {
        final record = await _offlineRecord(store, key, requireKey: true);
        if (record == null ||
            token.isCancelled ||
            _closed ||
            epoch != _offlineSessionEpoch) {
          continue;
        }
        final body = record['body'] as String?;
        final response = await _request(
          NetworkRequest(
            item.method,
            item.uri,
            headers: {
              ...(record['headers'] as Map).cast<String, String>(),
              if (record['idempotencyKey'] case final String key)
                'idempotency-key': key,
            },
            body: body == null ? null : NetworkBody.bytes(base64Decode(body)),
            options: RequestOptions(
              priority: RequestPriority.values[record['priority'] as int],
              timeout: Duration(milliseconds: record['timeout'] as int),
              cancellation: token,
              cachePartition: item.partition,
            ),
            followRedirects: record['follow'] as bool,
            maxRedirects: record['maxRedirects'] as int,
            persistentConnection: record['persistent'] as bool,
          ),
        );
        final retained =
            _transientStatus(response.statusCode) ||
            const {401, 403}.contains(response.statusCode);
        if (!retained) await _offlineExclusive(() => store.remove(key));
        results.add(
          OfflineResult(
            item.id,
            statusCode: response.statusCode,
            retained: retained && !token.isCancelled,
          ),
        );
        if (retained) break;
      } on NetworkFailure catch (failure) {
        results.add(
          OfflineResult(
            item.id,
            failure: failure,
            retained: !token.isCancelled,
          ),
        );
        if (!token.isCancelled) break;
      } finally {
        _offlineActive.remove(item.id);
      }
    }
    return results;
  }
}
