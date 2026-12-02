part of 'engine.dart';

/// A dataset and the server version or content hash it represents.
/// Treat snapshot values as immutable to preserve atomic updates.
class DeltaSnapshot<T> {
  const DeltaSnapshot(this.version, this.value);
  final String version;
  final T value;
}

/// Defines a server's version negotiation, patch format, and validation.
abstract interface class DeltaStrategy<T> {
  NetworkRequest fullRequest();

  /// Returns null when the current version cannot be used as a base.
  NetworkRequest? deltaRequest(DeltaSnapshot<T> current);

  FutureOr<DeltaSnapshot<T>> decodeFull(NetworkResponse response);

  /// Return null to request a full refresh. Validate version continuity and
  /// integrity here. Do not mutate the base while validating the update.
  FutureOr<DeltaSnapshot<T>?> applyDelta(
    DeltaSnapshot<T> current,
    NetworkResponse response,
  );
}

extension DeltaNetworkEngine on NetworkEngine {
  /// Creates a synchronizer for a single dataset and credential scope.
  DeltaSynchronizer<T> createDeltaSynchronizer<T>(
    DeltaStrategy<T> strategy, {
    DeltaSnapshot<T>? initial,
  }) {
    _checkOpen();
    return DeltaSynchronizer._(this, strategy, initial);
  }
}

/// Serializes dataset refreshes and publishes complete versions after validation.
class DeltaSynchronizer<T> {
  DeltaSynchronizer._(this._engine, this._strategy, this._current);
  final NetworkEngine _engine;
  final DeltaStrategy<T> _strategy;
  DeltaSnapshot<T>? _current;
  Future<void> _tail = Future.value();

  DeltaSnapshot<T>? get current => _current;

  /// Refreshes using a delta when possible and a full fetch when requested by
  /// the strategy. Each caller has an independent deadline including queue time.
  Future<DeltaSnapshot<T>> refresh({
    CancellationToken? cancellation,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (timeout <= Duration.zero) throw ArgumentError.value(timeout, 'timeout');
    _engine._checkOpen();
    final life = RequestLifetime(timeout, cancellation);
    _engine._active.add(life);
    final token = CancellationToken();
    unawaited(life.abort.then((_) => token.cancel()));
    final operation = _tail.then((_) => _refresh(life, token));
    _tail = operation.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    try {
      return await life.wait(operation);
    } finally {
      _engine._end(life);
    }
  }

  Future<DeltaSnapshot<T>> _refresh(
    RequestLifetime life,
    CancellationToken token,
  ) async {
    life.check();
    DeltaSnapshot<T>? next;
    final base = _current;
    if (base != null) {
      final request = _strategy.deltaRequest(base);
      if (request != null) {
        final response = await _engine._request(request, extra: token);
        life.check();
        next = await life.wait(
          Future.sync(() => _strategy.applyDelta(base, response)),
        );
      }
    }
    if (next == null) {
      life.check();
      final response = await _engine._request(
        _strategy.fullRequest(),
        extra: token,
      );
      life.check();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkFailure(
          FailureKind.transport,
          'Full synchronization returned HTTP ${response.statusCode}.',
        );
      }
      next = await life.wait<DeltaSnapshot<T>>(
        Future.sync(() => _strategy.decodeFull(response)),
      );
    }
    life.check();
    if (next.version.isEmpty) {
      throw const NetworkFailure(
        FailureKind.integrity,
        'Missing dataset version.',
      );
    }
    return _current = next;
  }
}
