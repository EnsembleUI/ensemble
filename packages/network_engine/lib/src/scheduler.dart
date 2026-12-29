import 'dart:async';
import 'dart:math';

import 'lifecycle.dart';
import 'models.dart';

class RequestScheduler {
  RequestScheduler(
    this.maximum,
    this.perOrigin,
    this.adaptive,
    this.maximumQueued,
  ) : _limit = maximum {
    if (maximum < 1 || perOrigin < 1 || maximumQueued < 1) {
      throw ArgumentError('Concurrency and queue limits must be positive.');
    }
  }

  final int maximum, perOrigin, maximumQueued;
  final bool adaptive;
  int _limit, _active = 0, _samples = 0;
  double? _latency, _throughput;
  double _failureRate = 0;
  final _origins = <String, int>{};
  final _pending = <_Waiter>[];

  /// Grants an idle slot synchronously without allocating a queue entry.
  /// A queued request retains precedence over a new caller.
  void Function()? tryReserve(String origin) {
    if (_pending.isNotEmpty ||
        _active >= _limit ||
        (_origins[origin] ?? 0) >= perOrigin) {
      return null;
    }
    return _grant(origin);
  }

  void Function() _grant(String origin) {
    _active++;
    _origins.update(origin, (value) => value + 1, ifAbsent: () => 1);
    var released = false;
    return () {
      if (released) return;
      released = true;
      _active--;
      if (_origins[origin] == 1) {
        _origins.remove(origin);
      } else {
        _origins.update(origin, (value) => value - 1);
      }
      if (_pending.isNotEmpty) _drain();
    };
  }

  Future<void Function()> reserve(
    String origin,
    RequestPriority priority,
    RequestLifetime lifetime,
  ) {
    lifetime.check();
    if (_pending.length >= maximumQueued) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'The request queue is full.',
      );
    }
    final waiter = _Waiter(origin, priority);
    _pending.add(waiter);
    unawaited(
      lifetime.abort.then((_) {
        if (_pending.remove(waiter)) {
          waiter.result.completeError(lifetime.failure!);
        }
      }),
    );
    _drain();
    return waiter.result.future;
  }

  void _drain() {
    while (_active < _limit) {
      _Waiter? next;
      var rank = -1;
      for (final waiter in _pending) {
        if ((_origins[waiter.origin] ?? 0) >= perOrigin) continue;
        if (adaptive &&
            _active >= max(1, _limit - 1) &&
            waiter.priority == RequestPriority.background &&
            waiter.age.elapsed.inSeconds < 2 &&
            _pending.any(
              (other) => other.priority != RequestPriority.background,
            )) {
          continue;
        }
        final current = max(
          0,
          waiter.priority.index - waiter.age.elapsed.inSeconds ~/ 2,
        );
        if (rank < 0 || current < rank) {
          next = waiter;
          rank = current;
        }
      }
      if (next == null) return;
      final origin = next.origin;
      _pending.remove(next);
      next.result.complete(_grant(origin));
    }
  }

  Duration deadline(Duration cap, Duration floor) {
    if (!adaptive || _latency == null || cap <= floor) return cap;
    return Duration(
      microseconds: (_latency! * 8).round().clamp(
        floor.inMicroseconds,
        cap.inMicroseconds,
      ),
    );
  }

  void observe(Duration time, int bytes, bool failed) {
    if (!adaptive) return;
    final elapsed = max(1, time.inMicroseconds);
    final oldLatency = _latency ?? elapsed.toDouble();
    final throughput = bytes * Duration.microsecondsPerSecond / elapsed;
    final oldThroughput = _throughput ?? throughput;
    _latency = .8 * oldLatency + .2 * elapsed;
    if (bytes > 0) _throughput = .8 * oldThroughput + .2 * throughput;
    _failureRate = .8 * _failureRate + .2 * (failed ? 1 : 0);
    if (++_samples % 8 != 0) return;
    if (_failureRate > .2 ||
        elapsed > oldLatency * 2 ||
        (bytes > 0 && throughput < oldThroughput / 2)) {
      _limit = max(1, _limit ~/ 2);
    } else if (_failureRate < .1) {
      _limit = min(maximum, _limit + 1);
      _drain();
    }
  }
}

class _Waiter {
  _Waiter(this.origin, this.priority);
  final String origin;
  final RequestPriority priority;
  final age = Stopwatch()..start();
  final result = Completer<void Function()>();
}
