import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'storage.dart';

Future<NetworkStore> openStore(String location) async =>
    _FileStore(await Directory(location).create(recursive: true));

class _FileStore implements BinaryNetworkStore {
  _FileStore(this.directory);
  final Directory directory;

  File _file(String key) =>
      File('${directory.path}/${base64Url.encode(utf8.encode(key))}.record');

  @override
  Future<String?> read(String key) async {
    final bytes = await readBytes(key);
    return bytes == null ? null : utf8.decode(bytes);
  }

  @override
  Future<Uint8List?> readBytes(String key) async {
    try {
      return await _file(key).readAsBytes();
    } on PathNotFoundException {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) =>
      writeBytes(key, utf8.encode(value));

  @override
  Future<void> writeBytes(String key, Uint8List bytes) async {
    final temp = await directory.createTemp('.write-');
    try {
      final staged = await File('${temp.path}/record')
          .writeAsBytes(bytes, flush: true);
      await staged.rename(_file(key).path);
    } finally {
      await temp.delete(recursive: true);
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _file(key).delete();
    } on PathNotFoundException {
      // Removing an absent record is idempotent.
    }
  }

  @override
  Future<List<String>> keys(String prefix) async {
    final keys = <String>[];
    await for (final file in directory.list(followLinks: false)) {
      final name = file.uri.pathSegments.last;
      if (file is! File || !name.endsWith('.record')) continue;
      try {
        final key = utf8.decode(
          base64Url.decode(name.substring(0, name.length - 7)),
        );
        if (key.startsWith(prefix)) keys.add(key);
      } on FormatException {
        continue;
      }
    }
    return keys;
  }
}
