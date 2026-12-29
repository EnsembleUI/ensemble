part of 'engine.dart';

/// HTTP metadata and incrementally decoded records.
class ProgressiveResponse<T> {
  const ProgressiveResponse._(
    this.statusCode,
    this.headers,
    this.records,
    this.cancel,
  );
  final int statusCode;
  final Map<String, String> headers;
  final Stream<T> records;

  /// Releases the response if the caller chooses not to read its records.
  final Future<void> Function() cancel;
}

extension ProgressiveNetworkEngine on NetworkEngine {
  /// Decodes a successful streaming response with the supplied transformer.
  ///
  /// Inspect the status and headers before consuming records. For other
  /// statuses, the response body is released and the records stream is empty.
  Future<ProgressiveResponse<T>> sendProgressive<T>(
    NetworkRequest request,
    StreamTransformer<List<int>, T> decoder,
  ) async {
    final response = await send(request);
    final cancel = response.cancel!;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      await cancel();
      return ProgressiveResponse._(
        response.statusCode,
        response.headers,
        Stream<T>.empty(),
        cancel,
      );
    }
    return ProgressiveResponse._(
      response.statusCode,
      response.headers,
      _decodeProgressively(response.stream, decoder, cancel),
      cancel,
    );
  }
}

Stream<T> _decodeProgressively<T>(
  Stream<List<int>> body,
  StreamTransformer<List<int>, T> decoder,
  Future<void> Function() cancel,
) {
  late final StreamController<T> records;
  StreamSubscription<T>? decoded;

  void fail(Object error, StackTrace stack) {
    if (records.isClosed) return;
    records.addError(error, stack);
    unawaited(records.close());
    unawaited(cancel());
  }

  records = StreamController<T>(
    onListen: () {
      try {
        decoded = decoder
            .bind(body)
            .listen(
              (record) {
                if (!records.isClosed) records.add(record);
              },
              onError: fail,
              onDone: () {
                if (!records.isClosed) unawaited(records.close());
                unawaited(cancel());
              },
            );
      } catch (error, stack) {
        fail(error, stack);
      }
    },
    onPause: () => decoded?.pause(),
    onResume: () => decoded?.resume(),
    onCancel: () async {
      // Closing the input first wakes decoders waiting for their next chunk.
      await cancel();
      await decoded?.cancel();
    },
  );
  return records.stream;
}

/// Decodes newline-delimited JSON with a bounded record size in UTF-16 units.
class NdjsonDecoder extends StreamTransformerBase<List<int>, Object?> {
  NdjsonDecoder({this.maxRecordLength = 1024 * 1024}) {
    if (maxRecordLength < 1) {
      throw ArgumentError.value(maxRecordLength, 'maxRecordLength');
    }
  }
  final int maxRecordLength;

  @override
  Stream<Object?> bind(Stream<List<int>> stream) async* {
    final line = StringBuffer();
    await for (final chunk in utf8.decoder.bind(stream)) {
      for (var start = 0; start < chunk.length;) {
        final newline = chunk.indexOf('\n', start);
        final end = newline < 0 ? chunk.length : newline;
        if (line.length + end - start > maxRecordLength) {
          throw const FormatException('NDJSON record exceeds its limit.');
        }
        line.write(chunk.substring(start, end));
        if (newline < 0) break;
        final record = line.toString().trim();
        line.clear();
        if (record.isNotEmpty) yield jsonDecode(record);
        start = newline + 1;
      }
    }
    final record = line.toString().trim();
    if (record.isNotEmpty) yield jsonDecode(record);
  }
}

/// Decodes comma-separated UTF-8 rows with quoted fields and escaped quotes.
/// Limits each row in UTF-16 units, including delimiters and quotes.
class CsvDecoder extends StreamTransformerBase<List<int>, List<String>> {
  CsvDecoder({this.maxRowLength = 1024 * 1024}) {
    if (maxRowLength < 1) {
      throw ArgumentError.value(maxRowLength, 'maxRowLength');
    }
  }
  final int maxRowLength;

  @override
  Stream<List<String>> bind(Stream<List<int>> stream) async* {
    var row = <String>[];
    final field = StringBuffer();
    var quoted = false;
    var closingQuote = false;
    var skipLf = false;
    var length = 0;

    await for (final chunk in utf8.decoder.bind(stream)) {
      for (var i = 0; i < chunk.length; i++) {
        final code = chunk.codeUnitAt(i);
        if (skipLf) {
          skipLf = false;
          if (code == 10) continue;
        }
        if (++length > maxRowLength) {
          throw const FormatException('CSV row exceeds its limit.');
        }
        if (closingQuote && code == 34) {
          field.writeCharCode(code);
          closingQuote = false;
          quoted = true;
        } else if (quoted) {
          if (code == 34) {
            quoted = false;
            closingQuote = true;
          } else {
            field.writeCharCode(code);
          }
        } else if (code == 44 || code == 10 || code == 13) {
          row.add(field.toString());
          field.clear();
          closingQuote = false;
          if (code != 44) {
            yield row;
            row = [];
            length = 0;
            skipLf = code == 13;
          }
        } else if (code == 34 && field.isEmpty) {
          quoted = true;
        } else {
          if (closingQuote || code == 34) {
            throw const FormatException('Unexpected character in CSV field.');
          }
          field.writeCharCode(code);
        }
      }
    }
    if (quoted) throw const FormatException('Unclosed quoted CSV field.');
    if (length != 0) yield [...row, field.toString()];
  }
}
