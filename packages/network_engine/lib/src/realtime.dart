import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'models.dart';

/// An SSE message. The identifier is used for reconnection.
class SseEvent {
  const SseEvent(this.data, {this.event = 'message', this.id = ''});
  final String data, event, id;
}

Stream<SseEvent> sseEvents(
  Uri uri,
  Map<String, String> headers,
  RequestOptions options,
  int maxReconnects,
  Future<NetworkStreamResponse> Function(NetworkRequest) open,
) async* {
  var id = '';
  var retry = const Duration(seconds: 1);
  for (var attempt = 0; attempt <= maxReconnects; attempt++) {
    if (options.cancellation?.isCancelled == true) return;
    NetworkStreamResponse? response;
    try {
      response = await open(
        NetworkRequest(
          'GET',
          uri,
          options: options,
          headers: {
            ...headers,
            'accept': 'text/event-stream',
            if (id.isNotEmpty) 'last-event-id': id,
          },
        ),
      );
      if (response.statusCode == 204) return;
      final type = response.headers['content-type']
          ?.split(';')
          .first
          .trim()
          .toLowerCase();
      if (response.statusCode != 200 || type != 'text/event-stream') {
        throw const NetworkFailure(
          FailureKind.policy,
          'The endpoint did not return an SSE stream.',
        );
      }
      var fields = <String>[];
      var event = 'message';
      await for (final line
          in utf8.decoder
              .bind(response.stream)
              .transform(const LineSplitter())) {
        if (line.isEmpty) {
          if (fields.isNotEmpty) {
            yield SseEvent(fields.join('\n'), event: event, id: id);
          }
          fields = [];
          event = 'message';
          continue;
        }
        final colon = line.indexOf(':');
        final name = colon < 0 ? line : line.substring(0, colon);
        var value = colon < 0 ? '' : line.substring(colon + 1);
        if (value.startsWith(' ')) value = value.substring(1);
        switch (name) {
          case 'data':
            fields.add(value);
          case 'event':
            event = value.isEmpty ? 'message' : value;
          case 'id':
            if (!value.contains('\u0000')) id = value;
          case 'retry':
            final milliseconds = int.tryParse(value);
            if (milliseconds != null && milliseconds >= 0) {
              retry = Duration(milliseconds: milliseconds.clamp(100, 30000));
            }
        }
      }
    } on NetworkFailure catch (error) {
      if (error.kind == FailureKind.closed ||
          error.kind == FailureKind.cancelled) {
        return;
      }
      if (error.kind == FailureKind.policy || attempt == maxReconnects) rethrow;
    } finally {
      await response?.cancel?.call();
    }
    if (attempt == maxReconnects) return;
    final delay = Duration(
      milliseconds: (retry.inMilliseconds * (1 << attempt.clamp(0, 5))).clamp(
        100,
        30000,
      ),
    );
    if (options.cancellation case final cancellation?) {
      final result = Completer<void>();
      final timer = Timer(delay, result.complete);
      final remove = cancellation.listen(() {
        timer.cancel();
        if (!result.isCompleted) result.complete();
      });
      try {
        await result.future;
      } finally {
        remove();
        timer.cancel();
      }
    } else {
      await Future<void>.delayed(delay);
    }
  }
}

/// State of a reconnecting WebSocket session.
enum SocketState { connecting, open, reconnecting, closed }

/// Owns one WebSocket and any reconnect attempts.
class SocketSession {
  SocketSession.start(
    this._uri,
    this._protocols,
    this._maxReconnects,
    this._heartbeat,
    this._heartbeatMessage,
    this._reserve,
    this._onClose,
  ) {
    unawaited(_run());
  }

  final Uri _uri;
  final Iterable<String>? _protocols;
  final int _maxReconnects;
  final Duration? _heartbeat;
  final Object? _heartbeatMessage;
  final Future<void Function()> Function() _reserve;
  final void Function() _onClose;
  final _messages = StreamController<Object?>.broadcast();
  final _states = StreamController<SocketState>.broadcast();
  final _stopped = Completer<void>();
  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _subscription;
  SocketState _state = SocketState.connecting;
  bool _closed = false;
  Future<void>? _closing;
  SocketState get state => _state;
  Stream<SocketState> get states => _states.stream;
  Stream<Object?> get messages => _messages.stream;

  void _setState(SocketState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  void send(Object message) {
    if (_state != SocketState.open) {
      throw const NetworkFailure(FailureKind.closed, 'WebSocket is not open.');
    }
    _channel!.sink.add(message);
  }

  Future<void> _run() async {
    void Function()? release;
    try {
      release = await _reserve();
      for (var attempt = 0; attempt <= _maxReconnects && !_closed; attempt++) {
        _setState(
          attempt == 0 ? SocketState.connecting : SocketState.reconnecting,
        );
        Timer? heartbeat;
        final ended = Completer<void>();
        try {
          final channel = _channel = WebSocketChannel.connect(
            _uri,
            protocols: _protocols,
          );
          _subscription = channel.stream.listen(
            _messages.add,
            onError: (Object _, StackTrace _) {
              if (!ended.isCompleted) ended.complete();
            },
            onDone: () {
              if (!ended.isCompleted) ended.complete();
            },
          );
          await Future.any([
            channel.ready.timeout(const Duration(seconds: 15)),
            _stopped.future,
          ]);
          if (_closed) return;
          _setState(SocketState.open);
          if (_heartbeat case final interval?) {
            heartbeat = Timer.periodic(interval, (_) {
              try {
                channel.sink.add(_heartbeatMessage);
              } catch (_) {
                if (!ended.isCompleted) ended.complete();
              }
            });
          }
          await Future.any([ended.future, _stopped.future]);
          if (channel.closeCode == 1000) return;
        } catch (_) {
          // Connection failures consume a reconnect attempt.
        } finally {
          heartbeat?.cancel();
          await _disconnect();
        }
        if (!_closed && attempt < _maxReconnects) {
          final timerDone = Completer<void>();
          final delay = Duration(
            milliseconds: (500 * (1 << attempt.clamp(0, 6))).clamp(500, 30000),
          );
          final timer = Timer(delay, timerDone.complete);
          await Future.any([timerDone.future, _stopped.future]);
          timer.cancel();
        }
      }
    } on NetworkFailure catch (error) {
      if (!_closed) _messages.addError(error);
    } finally {
      release?.call();
      await close();
    }
  }

  Future<void> _disconnect() async {
    final subscription = _subscription;
    final channel = _channel;
    _subscription = null;
    _channel = null;
    try {
      await subscription?.cancel();
      await channel?.sink.close().timeout(const Duration(seconds: 2));
    } catch (_) {
      // A failed or already disconnected socket may reject close.
    }
  }

  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _closed = true;
    _stopped.complete();
    _setState(SocketState.closed);
    _onClose();
    await _disconnect();
    unawaited(_messages.close());
    unawaited(_states.close());
  }
}
