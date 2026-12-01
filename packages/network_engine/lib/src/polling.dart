part of 'engine.dart';

/// Timing and change detection for an opt-in polling subscription.
class PollingPolicy {
  const PollingPolicy({
    required this.interval,
    this.pauseInBackground = true,
    this.pauseWhenOffline = true,
    this.nextInterval,
    this.stopWhen,
    this.emitOnlyOnChange = false,
    this.hasChanged,
  });

  final Duration interval;
  final bool pauseInBackground, pauseWhenOffline, emitOnlyOnChange;
  final Duration Function(NetworkResponse)? nextInterval;
  final bool Function(NetworkResponse)? stopWhen;

  /// Overrides the default comparison of status and response bytes.
  final bool Function(NetworkResponse previous, NetworkResponse current)?
  hasChanged;
}

extension PollingNetworkEngine on NetworkEngine {
  /// Polls a replayable GET or HEAD with at most one request in flight.
  ///
  /// Supply connectivity and foreground signals with their initial states.
  /// Opt in to validator revalidation with a cache policy and a private
  /// partition when using credentials. Equivalent reads can opt in to the
  /// engine's in-flight deduplication. Cancel the subscription to stop polling.
  Stream<NetworkResponse> poll(
    NetworkRequest request, {
    required PollingPolicy policy,
    Stream<bool>? online,
    Stream<bool>? foreground,
    bool initiallyOnline = true,
    bool initiallyForeground = true,
  }) {
    if (!safeRead(request) || policy.interval <= Duration.zero) {
      throw ArgumentError(
        'Polling requires a bodyless read and a positive interval.',
      );
    }
    return _PollingSession(
      this,
      request,
      policy,
      online,
      foreground,
      initiallyOnline,
      initiallyForeground,
    ).stream;
  }
}

class _PollingSession {
  _PollingSession(
    this.engine,
    this.request,
    this.policy,
    this.onlineSignal,
    this.foregroundSignal,
    this.online,
    this.foreground,
  ) {
    _output = StreamController(
      onListen: () => unawaited(_run()),
      onPause: () => _signal(),
      onResume: _signal,
      onCancel: _cancel,
    );
  }

  final NetworkEngine engine;
  final NetworkRequest request;
  final PollingPolicy policy;
  final Stream<bool>? onlineSignal, foregroundSignal;
  bool online, foreground;
  bool _cancelled = false;
  late final StreamController<NetworkResponse> _output;
  final _requestCancellation = CancellationToken();
  Completer<void>? _changed;
  Stream<NetworkResponse> get stream => _output.stream;

  bool get _ready =>
      !_output.isPaused &&
      (online || !policy.pauseWhenOffline) &&
      (foreground || !policy.pauseInBackground);

  void _signal() {
    final pending = _changed;
    _changed = null;
    pending?.complete();
  }

  void _cancel() {
    _cancelled = true;
    _requestCancellation.cancel();
    _signal();
  }

  Future<void> _run() async {
    RequestLifetime? life;
    StreamSubscription<bool>? connectivity, lifecycle;
    try {
      final session = life = engine._begin(
        request.options,
        extra: _requestCancellation,
        unlimited: true,
      );
      session.check();
      void signalError(Object error, StackTrace stack) {
        if (!_cancelled && !session.isStopped) _output.addError(error, stack);
      }

      if (policy.pauseWhenOffline) {
        connectivity = onlineSignal?.listen((value) {
          online = value;
          _signal();
        }, onError: signalError);
      }
      if (policy.pauseInBackground) {
        lifecycle = foregroundSignal?.listen((value) {
          foreground = value;
          _signal();
        }, onError: signalError);
      }
      NetworkResponse? previous;
      while (true) {
        while (!_ready) {
          await session.wait((_changed ??= Completer<void>()).future);
        }
        session.check();
        NetworkResponse? result;
        try {
          result = await engine._request(request, extra: _requestCancellation);
        } on NetworkFailure catch (error, stack) {
          session.check();
          if (error.kind == FailureKind.closed) rethrow;
          _output.addError(error, stack);
        }
        session.check();
        var interval = policy.interval;
        if (result != null) {
          final changed =
              !policy.emitOnlyOnChange ||
              previous == null ||
              (policy.hasChanged?.call(previous, result) ??
                  !_samePollResponse(previous, result));
          if (changed) _output.add(result);
          if (policy.emitOnlyOnChange) previous = result;
          if (policy.stopWhen?.call(result) ?? false) break;
          interval = policy.nextInterval?.call(result) ?? interval;
          if (interval <= Duration.zero) {
            throw ArgumentError('The next polling interval must be positive.');
          }
        }
        await session.delay(interval);
      }
    } catch (error, stack) {
      if (!_cancelled) _output.addError(error, stack);
    } finally {
      if (life != null) engine._end(life);
      _requestCancellation.cancel();
      unawaited(_output.close());
      await Future.wait([?connectivity?.cancel(), ?lifecycle?.cancel()]);
    }
  }
}

bool _samePollResponse(NetworkResponse left, NetworkResponse right) {
  if (left.statusCode != right.statusCode ||
      left.bytes.length != right.bytes.length) {
    return false;
  }
  for (var i = 0; i < left.bytes.length; i++) {
    if (left.bytes[i] != right.bytes[i]) return false;
  }
  return true;
}
