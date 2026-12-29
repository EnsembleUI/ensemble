import 'dart:async';

import 'package:crypto/crypto.dart';

import 'models.dart';
import 'transfers_web.dart'
    if (dart.library.io) 'transfers_io.dart'
    as platform;

/// Progress in payload bytes. The total may be unavailable.
class TransferProgress {
  const TransferProgress(this.bytes, this.total);
  final int bytes;
  final int? total;
  double? get fraction => total == null || total == 0 ? null : bytes / total!;
}

/// A sink for downloads. Seekable implementations can retain partial data.
abstract class DownloadTarget {
  const DownloadTarget();
  bool get seekable => false;

  /// Protects staging state for the duration of one download.
  Future<void> exclusive(Future<void> Function() operation) => operation();
  Future<int> partialLength() async => 0;
  Future<String?> validator() async => null;
  Future<String?> source() async => null;
  Future<void> setResumeInfo(String? source, String? validator) async {}
  Future<void> write(Stream<List<int>> stream, {required bool append});
  Future<Stream<List<int>>> readPartial() async =>
      throw UnsupportedError('Target is not readable.');
  Future<void> commit() async {}
  Future<void> reset() async {}

  /// Wraps a caller-owned stream consumer.
  factory DownloadTarget.sink(
    Future<void> Function(Stream<List<int>>) consume,
  ) = _SinkTarget;
}

class _SinkTarget extends DownloadTarget {
  const _SinkTarget(this.consume);
  final Future<void> Function(Stream<List<int>>) consume;
  @override
  Future<void> write(Stream<List<int>> stream, {required bool append}) =>
      consume(stream);
}

/// Creates a target that stages downloads next to the destination file.
DownloadTarget fileDownloadTarget(String path) => platform.fileTarget(path);

Stream<List<int>> meterTransfer(
  Stream<List<int>> stream,
  int? total,
  int? rate,
  void Function(TransferProgress)? progress, {
  int offset = 0,
}) async* {
  if (rate != null && rate <= 0) {
    throw ArgumentError.value(rate, 'bytesPerSecond');
  }
  final elapsed = Stopwatch()..start();
  var bytes = offset;
  await for (final chunk in stream) {
    final interval = rate == null ? chunk.length : rate.clamp(1, 64 * 1024);
    for (var start = 0; start < chunk.length; start += interval) {
      final end = (start + interval).clamp(0, chunk.length);
      bytes += end - start;
      if (rate != null) {
        final expected = Duration(
          microseconds: ((bytes - offset) * 1000000 / rate).round(),
        );
        final wait = expected - elapsed.elapsed;
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }
      yield start == 0 && end == chunk.length
          ? chunk
          : chunk.sublist(start, end);
      progress?.call(TransferProgress(bytes, total));
    }
  }
}

Future<void> performDownload(
  Uri url,
  DownloadTarget target,
  RequestOptions options,
  Map<String, String> headers,
  Future<NetworkStreamResponse> Function(NetworkRequest) send,
  bool resumable,
  String? expectedHash,
  int? rate,
  void Function(TransferProgress)? progress,
) async {
  if ((resumable || expectedHash != null) && !target.seekable) {
    throw const NetworkFailure(
      FailureKind.policy,
      'Resume and integrity verification require a readable target.',
    );
  }
  if (rate != null && rate <= 0) {
    throw ArgumentError.value(rate, 'bytesPerSecond');
  }
  if (expectedHash != null &&
      !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(expectedHash)) {
    throw ArgumentError('SHA-256 must be a 64-character hexadecimal digest.');
  }
  final identity = url.removeFragment().toString();
  final validator = resumable ? await target.validator() : null;
  var offset = validator != null && await target.source() == identity
      ? await target.partialLength()
      : 0;
  Future<NetworkStreamResponse> open(int start) => send(
    NetworkRequest(
      'GET',
      url,
      options: options,
      headers: {
        ...headers,
        if (start > 0) ...{'range': 'bytes=$start-', 'if-range': validator!},
      },
    ),
  );
  var response = await open(offset);
  int? completeLength;
  if (offset > 0) {
    final range = RegExp(r'^bytes (\d+)-(\d+)/(\d+)$')
        .firstMatch(response.headers['content-range'] ?? '');
    final valid =
        response.statusCode == 206 &&
        range != null &&
        int.parse(range[1]!) == offset &&
        int.parse(range[2]!) == int.parse(range[3]!) - 1 &&
        int.parse(range[2]!) >= offset &&
        response.headers['etag'] == validator &&
        const {null, 'identity'}.contains(response.headers['content-encoding']);
    if (valid) {
      completeLength = int.parse(range[3]!);
    } else {
      offset = 0;
      await target.reset();
      if (response.statusCode != 200) {
        await response.cancel?.call();
        response = await open(0);
      }
    }
  }
  try {
    if ((offset == 0 && response.statusCode != 200) ||
        (offset > 0 && response.statusCode != 206)) {
      throw const NetworkFailure(
        FailureKind.transport,
        'The server did not return a downloadable response.',
      );
    }
    final etag = response.headers['etag'];
    if (offset == 0) {
      if (target.seekable) await target.reset();
      await target.setResumeInfo(
        identity,
        resumable &&
                etag != null &&
                etag.startsWith('"') &&
                etag.endsWith('"') &&
                const {
                  null,
                  'identity',
                }.contains(response.headers['content-encoding'])
            ? etag
            : null,
      );
    }
    completeLength ??=
        response.contentLength == null ||
            response.headers.containsKey('content-encoding')
        ? null
        : offset + response.contentLength!;
    var received = offset;
    var consumed = false;
    Stream<List<int>> counted() async* {
      await for (final chunk in response.stream) {
        received += chunk.length;
        yield chunk;
      }
      consumed = true;
    }

    await target.write(
      meterTransfer(counted(), completeLength, rate, progress, offset: offset),
      append: offset > 0,
    );
    if (!consumed || (completeLength != null && completeLength != received)) {
      throw const NetworkFailure(
        FailureKind.integrity,
        'The complete download body was not received.',
      );
    }
    if (expectedHash != null) {
      final actual = await sha256.bind(await target.readPartial()).single;
      if (actual.toString() != expectedHash.toLowerCase()) {
        await target.reset();
        throw const NetworkFailure(
          FailureKind.integrity,
          'Download SHA-256 did not match.',
        );
      }
    }
    if (options.cancellation?.isCancelled == true) {
      throw const NetworkFailure(FailureKind.cancelled, 'Transfer cancelled.');
    }
    await target.commit();
  } finally {
    await response.cancel?.call();
  }
}
