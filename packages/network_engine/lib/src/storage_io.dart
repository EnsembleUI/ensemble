import 'dart:convert';
import 'dart:io';

import 'storage.dart';

Future<NetworkStore> openStore(String location) async =>
    _FileStore(await Directory(location).create(recursive: true));

class _FileStore implements NetworkStore {
  _FileStore(this.directory);
  final Directory directory;

  File _file(String key) =>
      File('${directory.path}/${base64Url.encode(utf8.encode(key))}.record');

  @override
  Future<String?> read(String key) async {
    final file = _file(key);
    try {
      return await file.readAsString();
    } on PathNotFoundException {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    final temp = await directory.createTemp('.write-');
    try {
      final staged = await File('${temp.path}/record')
          .writeAsString(value, flush: true);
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
