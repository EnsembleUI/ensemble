import 'dart:math';

import 'package:network_engine/network_engine.dart';

class TestStorageKeys implements StorageKeyProvider {
  final _random = Random.secure();
  final _active = <String, String>{};
  final _keys = <(String, String), StorageEncryptionKey>{};
  int uses = 0;
  int _sequence = 0;
  bool available = true;

  String rotate(String scope) {
    final id = 'key-${++_sequence}';
    _keys[(scope, id)] = StorageEncryptionKey(
      id,
      List.generate(32, (_) => _random.nextInt(256)),
    );
    return _active[scope] = id;
  }

  void forget(String scope, String id) => _keys.remove((scope, id));

  @override
  Future<StorageEncryptionKey> currentKey(String scope) async {
    uses++;
    if (!available) throw StateError('private provider detail');
    return _keys[(scope, _active[scope] ?? rotate(scope))]!;
  }

  @override
  Future<StorageEncryptionKey?> keyForId(String scope, String id) async {
    uses++;
    if (!available) throw StateError('private provider detail');
    return _keys[(scope, id)];
  }
}
