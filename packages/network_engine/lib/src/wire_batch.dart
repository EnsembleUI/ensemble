part of 'engine.dart';

/// A logical operation in a server-defined batch. All items use the credentials
/// and security policy of the batch endpoint request.
class BatchItem<T> {
  const BatchItem(this.id, this.value);
  final String id;
  final T value;
}

/// Application-defined encoding and ID-based decoding for a batch endpoint.
/// Results can represent either success or an item-level failure.
abstract interface class BatchCodec<Input, Output> {
  List<int> encode(List<BatchItem<Input>> items);
  Map<String, Output> decode(NetworkResponse response);
}

extension WireBatchNetworkEngine on NetworkEngine {
  /// Batches items submitted to this handle over [window], up to [maxItems].
  ///
  /// The endpoint must support POST batching. Create a separate handle for
  /// every credential scope. The engine prepares the envelope normally.
  WireBatcher<Input, Output> createBatcher<Input, Output>(
    Uri endpoint, {
    required BatchCodec<Input, Output> codec,
    Map<String, String> headers = const {},
    RequestOptions options = const RequestOptions(),
    Duration window = const Duration(milliseconds: 5),
    int maxItems = 20,
    int maxBodyBytes = 1024 * 1024,
  }) {
    _checkOpen();
    _validateUri(endpoint);
    if (window < Duration.zero || maxItems < 1 || maxBodyBytes < 1) {
      throw ArgumentError(
        'A batch needs a nonnegative window and positive limits.',
      );
    }
    return WireBatcher._(
      this,
      endpoint,
      codec,
      Map.unmodifiable(headers),
      options,
      window,
      maxItems,
      maxBodyBytes,
    );
  }
}

/// A bounded-window handle for one endpoint and credential scope.
class WireBatcher<Input, Output> {
  WireBatcher._(
    this._engine,
    this._endpoint,
    this._codec,
    this._headers,
    this._options,
    this._window,
    this._maxItems,
    this._maxBodyBytes,
  );

  final NetworkEngine _engine;
  final Uri _endpoint;
  final BatchCodec<Input, Output> _codec;
  final Map<String, String> _headers;
  final RequestOptions _options;
  final Duration _window;
  final int _maxItems, _maxBodyBytes;
  List<_BatchSubmission<Input, Output>> _pending = [];
  Timer? _timer;
  int _id = 0;

  /// Queues one item. Its deadline includes time spent in the batch window.
  Future<Output> submit(
    Input value, {
    CancellationToken? cancellation,
    Duration? timeout,
  }) async {
    final lifetime = _engine._begin(
      timeout == null ? _options : _options.withTimeout(timeout),
      extra: cancellation,
    );
    _BatchSubmission<Input, Output>? submission;
    try {
      lifetime.check();
      final item = submission = _BatchSubmission(
        BatchItem('${++_id}', value),
        lifetime,
      );
      _pending.add(item);
      final result = lifetime.wait(item.result.future);
      if (_pending.length >= _maxItems) {
        _flush();
      } else {
        _timer ??= Timer(_window, _flush);
      }
      return await result;
    } finally {
      if (submission != null) {
        if (_pending.remove(submission) && _pending.isEmpty) {
          _timer?.cancel();
          _timer = null;
        }
        submission.release?.call();
      }
      _engine._end(lifetime);
    }
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;
    final items = _pending.where((entry) => !entry.lifetime.isStopped).toList();
    _pending = [];
    if (items.isEmpty) return;
    final token = CancellationToken();
    var remaining = items.length;
    for (final item in items) {
      item.release = () {
        if (--remaining == 0) token.cancel();
      };
    }
    unawaited(_send(items, token));
  }

  Future<void> _send(
    List<_BatchSubmission<Input, Output>> items,
    CancellationToken token,
  ) async {
    try {
      final body = _codec.encode(
        List.unmodifiable(items.map((item) => item.input)),
      );
      if (body.length > _maxBodyBytes) {
        throw const NetworkFailure(
          FailureKind.capacity,
          'Encoded batch exceeds its body limit.',
        );
      }
      final response = await _engine._request(
        NetworkRequest(
          'POST',
          _endpoint,
          headers: _headers,
          options: _options,
          body: NetworkBody.bytes(body),
          followRedirects: false,
        ),
        extra: token,
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkFailure(
          FailureKind.transport,
          'Batch endpoint returned HTTP ${response.statusCode}.',
        );
      }
      final values = _codec.decode(response);
      for (final item in items) {
        if (values.containsKey(item.input.id)) {
          item.result.complete(values[item.input.id] as Output);
        } else {
          item.result.completeError(
            const NetworkFailure(
              FailureKind.integrity,
              'Batch response omitted an item.',
            ),
          );
        }
      }
    } catch (error, stack) {
      for (final item in items) {
        if (!item.result.isCompleted) item.result.completeError(error, stack);
      }
    }
  }
}

class _BatchSubmission<Input, Output> {
  _BatchSubmission(this.input, this.lifetime);
  final BatchItem<Input> input;
  final RequestLifetime lifetime;
  final result = Completer<Output>();
  void Function()? release;
}
