import 'dart:async';

import 'models.dart';

/// Extends a transport's source controller with engine lifecycle callbacks.
class ManagedBody {
  ManagedBody(this._stopSource, {required void Function(bool) suspend}) {
    _controller = StreamController<List<int>>(
      sync: true,
      onListen: () {
        suspend(false);
        _closeWhenReady();
      },
      onPause: () => suspend(true),
      onResume: () {
        suspend(false);
        _closeWhenReady();
      },
      onCancel: () => cancel(),
    );
  }

  final Future<void> Function() _stopSource;
  late final StreamController<List<int>> _controller;
  Stream<List<int>> get stream => _controller.stream;
  bool get hasListener => _controller.hasListener;
  void Function(int, bool)? _onDone;
  NetworkFailure? Function()? _failure;
  bool _countBytes = false;
  bool _sourceDone = false;
  bool _cancelling = false;
  bool _terminalEmitted = false;
  int _bytes = 0;
  NetworkFailure? _error;
  Future<void>? _cleanup;

  void bind(
    void Function(int, bool) onDone, {
    required bool countBytes,
    required NetworkFailure? Function() failure,
  }) {
    _onDone = onDone;
    _countBytes = countBytes;
    _failure = failure;
  }

  /// The native producer transfers ownership of each chunk to this stream.
  void add(List<int> bytes) {
    if (_cancelling || _sourceDone) return;
    if (_countBytes) _bytes += bytes.length;
    _controller.add(bytes);
  }

  void sourceDone([NetworkFailure? error]) {
    _sourceDone = true;
    _error ??= error;
    if (!_cancelling) _closeWhenReady();
  }

  void _closeWhenReady() {
    if (_sourceDone && _controller.hasListener && !_controller.isPaused) {
      // A synchronous controller can enter here from its onListen callback.
      scheduleMicrotask(() {
        if (!_cancelling && !_controller.isPaused) _closeStream();
      });
    }
  }

  void _closeStream() {
    if (_terminalEmitted) return;
    _terminalEmitted = true;
    if (_error case final error?) _controller.addError(error);
    unawaited(_controller.close());
  }

  Future<void> cancel([NetworkFailure? error]) {
    _error = _failure?.call() ?? error ?? _error;
    return _cleanup ??= _cancel();
  }

  Future<void> _cancel() async {
    _cancelling = true;
    try {
      if (!_sourceDone) await _stopSource();
    } finally {
      // Don't wait for close: an unlistened or paused stream may never
      // deliver its terminal event. Release the engine slot regardless.
      final onDone = _onDone;
      _onDone = null;
      _failure = null;
      onDone?.call(_bytes, _error != null);
      _closeStream();
    }
  }
}

class ManagedStreamResponse extends NetworkStreamResponse {
  ManagedStreamResponse(
    this.body, {
    required super.statusCode,
    required Map<String, String> headers,
    super.contentLength,
    super.url,
    super.isRedirect,
    super.protocol,
    super.reasonPhrase,
    super.persistentConnection,
    super.completionMetrics,
    this.ownsChunks = true,
  }) : super(
         headers: Map.unmodifiable(headers),
         stream: body.stream,
         cancel: body.cancel,
       );

  final ManagedBody body;
  final bool ownsChunks;
}
