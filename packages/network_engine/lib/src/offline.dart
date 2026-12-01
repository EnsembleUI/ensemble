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
    return _offlineExclusive(() async {
      _checkOpen();
      if ((await store.keys(_offlinePrefix)).length >= offlineLimit) {
        throw const NetworkFailure(
          FailureKind.capacity,
          'Offline queue is full.',
        );
      }
      final random = Random.secure();
      final created = DateTime.now().toUtc();
      final id =
          '${created.microsecondsSinceEpoch}-${List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
      final record = jsonEncode({
        'method': request.method,
        'uri': request.uri.toString(),
        'created': created.toIso8601String(),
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
  Future<List<OfflineOperation>> inspectOffline() async {
    _checkOpen();
    final store = _offlineStorage;
    final keys = await store.keys(_offlinePrefix)
      ..sort();
    final items = <OfflineOperation>[];
    for (final key in keys) {
      final raw = await store.read(key);
      if (raw == null) continue;
      final record = jsonDecode(raw) as Map<String, dynamic>;
      items.add(
        OfflineOperation(
          key.substring(_offlinePrefix.length),
          record['method'] as String,
          Uri.parse(record['uri'] as String),
          DateTime.parse(record['created'] as String),
        ),
      );
    }
    return items;
  }

  /// Removes a queued record and cancels an in-progress replay when possible.
  Future<void> cancelOffline(String id) {
    _checkOpen();
    _offlineActive[id]?.cancel();
    return _offlineExclusive(
      () => _offlineStorage.remove('$_offlinePrefix$id'),
    );
  }

  /// Replays persisted records serially. Concurrent callers share the same flush.
  Future<List<OfflineResult>> flushOffline() {
    _checkOpen();
    return _flush ??= _flushOffline().whenComplete(() => _flush = null);
  }

  Future<List<OfflineResult>> _flushOffline() async {
    final store = _offlineStorage;
    final results = <OfflineResult>[];
    for (final item in await inspectOffline()) {
      if (_closed) break;
      final token = CancellationToken();
      _offlineActive[item.id] = token;
      final key = '$_offlinePrefix${item.id}';
      try {
        final raw = await store.read(key);
        if (raw == null || token.isCancelled || _closed) continue;
        final record = jsonDecode(raw) as Map<String, dynamic>;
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
