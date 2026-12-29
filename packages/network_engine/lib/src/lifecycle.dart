import 'dart:async';

import 'models.dart';

class RequestLifetime {
  RequestLifetime(
    Duration? timeout,
    CancellationToken? token, [
    CancellationToken? extra,
  ]) {
    if (timeout != null) {
      _timer = Timer(
        timeout,
        () => stop(FailureKind.timeout, 'Request deadline exceeded.'),
      );
    }
    _removeToken = token?.listen(_cancel);
    _removeExtra = extra?.listen(_cancel);
  }

  final _signal = Completer<void>();
  void Function()? _removeToken, _removeExtra;
  Timer? _timer;
  NetworkFailure? failure;
  int? cacheGeneration;
  void Function()? _interrupt;

  Future<void> get abort => _signal.future;

  void _cancel() => stop(FailureKind.cancelled, 'Request cancelled.');

  bool get isStopped => failure != null;

  RequestTiming? timing;

  void stop(FailureKind kind, String message) {
    if (isStopped) return;
    failure = NetworkFailure(kind, message);
    _signal.complete();
    if (_interrupt case final interrupt?) scheduleMicrotask(interrupt);
    dispose();
  }

  void check() {
    final error = failure;
    if (error != null) throw error;
  }

  Future<T> wait<T>(Future<T> operation) {
    // Headers, body and policy waits normally run in sequence. Reuse the
    // interrupt slot and avoid a per-phase abort future on that path.
    if (_interrupt != null) {
      return Future.any([operation, abort.then<T>((_) => throw failure!)]);
    }
    final result = Completer<T>.sync();
    void interrupt() {
      if (result.isCompleted) return;
      _interrupt = null;
      result.completeError(failure!);
    }

    _interrupt = interrupt;
    unawaited(
      operation.then<void>(
        (value) {
          if (result.isCompleted) return;
          if (failure != null) {
            interrupt();
          } else {
            _interrupt = null;
            result.complete(value);
          }
        },
        onError: (Object error, StackTrace stack) {
          if (result.isCompleted) return;
          if (failure != null) {
            interrupt();
          } else {
            _interrupt = null;
            result.completeError(error, stack);
          }
        },
      ),
    );
    if (failure != null) scheduleMicrotask(interrupt);
    return result.future;
  }

  Future<void> delay(Duration duration) async {
    final elapsed = Completer<void>();
    final timer = Timer(duration, elapsed.complete);
    try {
      await wait(elapsed.future);
    } finally {
      timer.cancel();
    }
  }

  void dispose() {
    _timer?.cancel();
    _removeToken?.call();
    _removeExtra?.call();
    _removeToken = _removeExtra = null;
  }
}

// Allocated only when a caller installs a diagnostic observer.
class RequestTiming {
  final _watch = Stopwatch()..start();
  Duration? prepared, reserved, dispatched, headers, bodyStarted, bodyFinished;
  Duration get elapsed => _watch.elapsed;
}
