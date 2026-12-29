import 'dart:convert';
import 'dart:io';

import 'models.dart';
import 'transfers.dart';

DownloadTarget fileTarget(String path) => _FileTarget(path);

class _FileTarget extends DownloadTarget {
  _FileTarget(String path)
    : destination = File(path),
      partial = File('$path.network-part'),
      metadata = File('$path.network-part.json');
  final File destination, partial, metadata;

  @override
  bool get seekable => true;

  static final _activePaths = <Uri>{};

  @override
  Future<void> exclusive(Future<void> Function() operation) async {
    final path = destination.absolute.uri.normalizePath();
    if (!_activePaths.add(path)) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'A download already owns this destination.',
      );
    }
    try {
      await operation();
    } finally {
      _activePaths.remove(path);
    }
  }

  Future<Map<String, dynamic>?> _info() async {
    try {
      return jsonDecode(await metadata.readAsString()) as Map<String, dynamic>;
    } on PathNotFoundException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<int> partialLength() async =>
      await partial.exists() ? partial.length() : 0;

  @override
  Future<String?> validator() async => (await _info())?['etag'] as String?;

  @override
  Future<String?> source() async => (await _info())?['source'] as String?;

  @override
  Future<void> setResumeInfo(String? source, String? validator) async {
    if (validator != null) {
      await metadata.parent.create(recursive: true);
      await metadata.writeAsString(
        jsonEncode({'source': source, 'etag': validator}),
        flush: true,
      );
    }
  }

  @override
  Future<void> write(Stream<List<int>> stream, {required bool append}) async {
    await partial.parent.create(recursive: true);
    final output = await partial.open(
      mode: append ? FileMode.append : FileMode.write,
    );
    try {
      await for (final chunk in stream) {
        await output.writeFrom(chunk);
      }
      await output.flush();
    } finally {
      await output.close();
    }
  }

  @override
  Future<Stream<List<int>>> readPartial() async => partial.openRead();

  @override
  Future<void> commit() async {
    await partial.rename(destination.path);
    await _delete(metadata);
  }

  @override
  Future<void> reset() async {
    await _delete(partial);
    await _delete(metadata);
  }

  Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on PathNotFoundException {
      // A new transfer has no staging file.
    }
  }
}
