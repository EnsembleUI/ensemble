import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'models.dart';
import 'storage_web.dart' if (dart.library.io) 'storage_io.dart' as platform;

/// Storage contract for cache and offline records. Writes replace a whole record.
abstract interface class NetworkStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
  Future<List<String>> keys(String prefix);
}

/// Optional raw binary support for persistent cache formats.
abstract interface class BinaryNetworkStore implements NetworkStore {
  Future<Uint8List?> readBytes(String key);
  Future<void> writeBytes(String key, Uint8List bytes);
}

/// Byte-bounded least-recently-used store.
class MemoryNetworkStore implements NetworkStore {
  MemoryNetworkStore({this.maxBytes = 8 * 1024 * 1024}) {
    if (maxBytes <= 0) throw ArgumentError.value(maxBytes, 'maxBytes');
  }

  final int maxBytes;
  final _values = <String, (String, int)>{};
  int _bytes = 0;

  @override
  Future<String?> read(String key) async {
    final entry = _values.remove(key);
    if (entry != null) _values[key] = entry;
    return entry?.$1;
  }

  @override
  Future<void> write(String key, String value) async {
    _delete(key);
    final size = utf8.encode(key).length + utf8.encode(value).length;
    if (size > maxBytes) return;
    while (_bytes + size > maxBytes) {
      _delete(_values.keys.first);
    }
    _values[key] = (value, size);
    _bytes += size;
  }

  void _delete(String key) {
    _bytes -= _values.remove(key)?.$2 ?? 0;
  }

  @override
  Future<void> remove(String key) async => _delete(key);

  @override
  Future<List<String>> keys(String prefix) async =>
      _values.keys.where((key) => key.startsWith(prefix)).toList();
}

/// Opens storage in a caller-owned directory (native) or database (web).
Future<NetworkStore> openNetworkStore(String location) =>
    platform.openStore(location);

/// Metadata for a persisted operation. The body and headers remain in storage.
class OfflineOperation {
  const OfflineOperation(
    this.id,
    this.method,
    this.uri,
    this.createdAt, {
    this.partition,
  });
  final String id, method;
  final Uri uri;
  final DateTime createdAt;
  final String? partition;
}

/// A replay outcome. Retained operations can be flushed again.
class OfflineResult {
  const OfflineResult(
    this.id, {
    this.statusCode,
    this.failure,
    required this.retained,
  });
  final String id;
  final int? statusCode;
  final NetworkFailure? failure;
  final bool retained;
}
