import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart';

import 'storage.dart';

Future<NetworkStore> openStore(String location) async {
  final request = window.indexedDB.open(location, 1);
  request.onupgradeneeded = ((Event _) {
    (request.result as IDBDatabase).createObjectStore('records');
  }).toJS;
  return _IndexedStore(await _result(request) as IDBDatabase);
}

Future<JSAny?> _result(IDBRequest request) {
  final result = Completer<JSAny?>();
  request.onsuccess = ((Event _) => result.complete(request.result)).toJS;
  request.onerror = ((Event _) => result.completeError(
    StateError('IndexedDB request failed.'),
  )).toJS;
  return result.future;
}

class _IndexedStore implements BinaryNetworkStore {
  _IndexedStore(this.database);
  final IDBDatabase database;

  Future<void> _mutate(void Function(IDBObjectStore) change) {
    final transaction = database.transaction('records'.toJS, 'readwrite');
    final done = Completer<void>();
    transaction.oncomplete = ((Event _) => done.complete()).toJS;
    transaction.onabort = ((Event _) => done.completeError(
      StateError('IndexedDB transaction aborted.'),
    )).toJS;
    change(transaction.objectStore('records'));
    return done.future;
  }

  IDBObjectStore get _reader =>
      database.transaction('records'.toJS).objectStore('records');

  @override
  Future<String?> read(String key) async =>
      (await _result(_reader.get(key.toJS)) as JSString?)?.toDart;

  @override
  Future<void> write(String key, String value) =>
      _mutate((store) => store.put(value.toJS, key.toJS));

  @override
  Future<Uint8List?> readBytes(String key) async {
    final value = await _result(_reader.get(key.toJS));
    if (value == null) return null;
    if (!value.isA<JSUint8Array>()) throw const FormatException();
    return (value as JSUint8Array).toDart;
  }

  @override
  Future<void> writeBytes(String key, Uint8List bytes) =>
      _mutate((store) => store.put(bytes.toJS, key.toJS));

  @override
  Future<void> remove(String key) => _mutate((store) => store.delete(key.toJS));

  @override
  Future<List<String>> keys(String prefix) async =>
      ((await _result(_reader.getAllKeys())) as JSArray<JSString>).toDart
          .map((key) => key.toDart)
          .where((key) => key.startsWith(prefix))
          .toList();
}
