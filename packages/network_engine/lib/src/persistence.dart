import 'dart:async';
import 'dart:convert';
import 'dart:typed_data' show BytesBuilder;

import 'package:crypto/crypto.dart' as hashes;
import 'package:cryptography/cryptography.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart'
    show BackgroundAesGcm, FlutterCryptography;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';
import 'storage.dart';

/// A versioned AES-256 key held by the application's secure key provider.
class StorageEncryptionKey {
  StorageEncryptionKey(this.id, List<int> bytes)
    : _secret = SecretKey(List<int>.unmodifiable(bytes)) {
    if (!_validKeyId(id) ||
        bytes.length != 32 ||
        bytes.any((byte) => byte < 0 || byte > 255)) {
      throw ArgumentError('Supply an opaque key ID and exactly 32 key bytes.');
    }
  }

  final String id;
  final SecretKey _secret;
}

/// Supplies the current key and historical decryption keys for a stable scope.
///
/// Implementations must store keys separately from [NetworkStore] records.
/// Never reuse a key ID for different key material within a scope.
abstract interface class StorageKeyProvider {
  Future<StorageEncryptionKey> currentKey(String scope);
  Future<StorageEncryptionKey?> keyForId(String scope, String id);
}

/// Provider backed by the operating system's secure storage on native Flutter.
///
/// Web applications must supply their own provider for encrypted persistence.
class PlatformStorageKeyProvider implements StorageKeyProvider {
  const PlatformStorageKeyProvider();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
    mOptions: MacOsOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
    wOptions: WindowsOptions(useBackwardCompatibility: false),
  );
  static final _rings = <String, Map<String, dynamic>>{};
  static final _pending = <String, Future<void>>{};

  @override
  Future<StorageEncryptionKey> currentKey(String scope) =>
      _exclusive(scope, (name) async {
        final ring = await _load(name);
        final id = ring['current'] as String?;
        if (id != null) {
          return _readKey(ring, id) ?? (throw _keyUnavailable);
        }
        return _append(name, ring);
      });

  @override
  Future<StorageEncryptionKey?> keyForId(String scope, String id) =>
      _exclusive(scope, (name) async => _readKey(await _load(name), id));

  /// Activates a new key without removing keys needed by existing records.
  Future<String> rotate(String scope) => _exclusive(
    scope,
    (name) async => (await _append(name, await _load(name))).id,
  );

  /// Removes an old key after all records that require it have been rewritten.
  Future<void> forgetRetiredKey(String scope, String id) => _exclusive(scope, (
    name,
  ) async {
    final ring = await _load(name);
    if (ring['current'] == id) {
      throw const NetworkFailure(
        FailureKind.policy,
        'The active storage encryption key cannot be removed.',
      );
    }
    final keys = Map<String, dynamic>.of(ring['keys'] as Map<String, dynamic>);
    if (keys.remove(id) != null) {
      await _save(name, {'current': ring['current'], 'keys': keys});
    }
  });

  Future<T> _exclusive<T>(String scope, Future<T> Function(String) action) {
    if (kIsWeb) return Future.error(_keyUnavailable);
    final name = 'network-engine.keys.${_digest(scope)}';
    final operation = (_pending[name] ?? Future<void>.value()).then(
      (_) => action(name),
    );
    late final Future<void> tail;
    tail = operation
        .then<void>((_) {}, onError: (Object _, StackTrace _) {})
        .whenComplete(() {
          if (identical(_pending[name], tail)) _pending.remove(name);
        });
    _pending[name] = tail;
    return operation;
  }

  Future<Map<String, dynamic>> _load(String name) async {
    if (_rings[name] case final cached?) return cached;
    try {
      final stored = await _storage.read(key: name);
      final result = stored == null
          ? <String, dynamic>{'keys': <String, dynamic>{}}
          : jsonDecode(stored) as Map<String, dynamic>;
      final keys = result['keys'] as Map<String, dynamic>;
      if (stored != null &&
          (result['current'] is! String ||
              !keys.containsKey(result['current']))) {
        throw _keyUnavailable;
      }
      return _rings[name] = result;
    } catch (_) {
      throw _keyUnavailable;
    }
  }

  Future<StorageEncryptionKey> _append(
    String name,
    Map<String, dynamic> ring,
  ) async {
    final cipher = AesGcm.with256bits();
    final keys = Map<String, dynamic>.of(ring['keys'] as Map<String, dynamic>);
    String id;
    do {
      id = base64UrlEncode(cipher.newNonce()).replaceAll('=', '');
    } while (keys.containsKey(id));
    final bytes = await (await cipher.newSecretKey()).extractBytes();
    keys[id] = base64Encode(bytes);
    await _save(name, {'current': id, 'keys': keys});
    return StorageEncryptionKey(id, bytes);
  }

  Future<void> _save(String name, Map<String, dynamic> ring) async {
    try {
      await _storage.write(key: name, value: jsonEncode(ring));
      _rings[name] = ring;
    } catch (_) {
      throw _keyUnavailable;
    }
  }

  StorageEncryptionKey? _readKey(Map<String, dynamic> ring, String id) {
    try {
      final value = (ring['keys'] as Map<String, dynamic>)[id];
      return value == null
          ? null
          : StorageEncryptionKey(id, base64Decode(value as String));
    } catch (_) {
      throw _keyUnavailable;
    }
  }
}

/// A named persistent store. Create one engine owner for each namespace.
class NetworkPersistence {
  NetworkPersistence.encrypted(
    this.store, {
    required this.namespace,
    StorageKeyProvider keys = const PlatformStorageKeyProvider(),
    // Keep the explicit public parameter name for tooling on older SDKs.
    // ignore: prefer_initializing_formals
  }) : _keys = keys,
       allowSensitiveData = true {
    _validateNamespace();
  }

  /// Explicitly opts in to plaintext at rest. Private cache records and
  /// offline operations are excluded unless [allowSensitiveData] is also true.
  NetworkPersistence.unencrypted(
    this.store, {
    required this.namespace,
    this.allowSensitiveData = false,
  }) : _keys = null {
    _validateNamespace();
  }

  final NetworkStore store;
  final String namespace;
  final StorageKeyProvider? _keys;
  final bool allowSensitiveData;

  bool get isEncrypted => _keys != null;

  /// Key provider scope for this configuration's cache records.
  String get cacheKeyScope => _scope('cache');

  /// Key provider scope for this configuration's offline records.
  String get offlineKeyScope => _scope('offline');

  /// Stable key scope for opaque persistent cache identifiers.
  /// Retain this key across cache record encryption rotations.
  String get cacheIndexKeyScope => _scope('cache-index');

  String _scope(String purpose) => 'network-engine.v1.$purpose.$namespace';

  void _validateNamespace() {
    if (namespace.trim().isEmpty || namespace.length > 256) {
      throw ArgumentError('Use a stable, unique storage namespace.');
    }
  }
}

// Internal boundary shared by the HTTP cache and offline queue.
class PersistentRecords implements NetworkStore {
  PersistentRecords(
    this.settings,
    String purpose,
    this.onRejected, {
    int format = 1,
  }) : scope = settings._scope(purpose),
       _prefix =
           'ne$format${settings.isEncrypted ? 'e' : 'p'}:${_digest(settings._scope(purpose))}:';

  final NetworkPersistence settings;
  final String scope;
  final String _prefix;
  final void Function() onRejected;
  late final _cipher =
      !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.linux ||
              defaultTargetPlatform == TargetPlatform.windows)
      ? BackgroundAesGcm(secretKeyLength: 32)
      : FlutterCryptography.defaultInstance.aesGcm(secretKeyLength: 32);
  Future<void>? _tail;
  Future<hashes.Hmac>? _index;

  Future<String> cacheKey(String logicalKey) async {
    if (!settings.isEncrypted) return logicalKey;
    final index = await (_index ??= _loadIndex());
    return 'cache:${index.convert(utf8.encode(logicalKey))}';
  }

  Future<hashes.Hmac> _loadIndex() async {
    try {
      final key = await settings._keys!.currentKey(settings.cacheIndexKeyScope);
      return hashes.Hmac(hashes.sha256, await key._secret.extractBytes());
    } catch (_) {
      _index = null;
      throw _keyUnavailable;
    }
  }

  Future<T> _exclusive<T>(Future<T> Function() action) {
    final operation = (_tail ?? Future<void>.value()).then((_) => action());
    _tail = operation.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return operation;
  }

  String _key(String key) => '$_prefix$key';

  @override
  Future<List<String>> keys(String prefix) async => [
    for (final key in await settings.store.keys(_key(prefix)))
      key.substring(_prefix.length),
  ];

  @override
  Future<String?> read(String key) => _exclusive(() => _read(key));

  Future<String?> _read(String key) async {
    try {
      final raw = await settings.store.read(_key(key));
      if (raw == null || settings._keys == null) return raw;
      final (id, box) = _decode(raw);
      final secret = await _historicalKey(id);
      if (secret == null) throw _keyUnavailable;
      final clear = await _cipher.decrypt(
        box,
        secretKey: secret._secret,
        aad: _aad(key, id),
      );
      return utf8.decode(clear);
    } on FormatException {
      await _reject(key);
    } on TypeError {
      await _reject(key);
    } on SecretBoxAuthenticationError {
      await _reject(key);
    }
    return null;
  }

  (String, SecretBox) _decode(String raw) {
    // Bound corrupt envelopes before decoding and allocating their fields.
    if (raw.length > 64 * 1024 * 1024) throw const FormatException();
    final value = jsonDecode(raw) as List;
    if (value.length != 5 || value[0] != 1) throw const FormatException();
    final id = value[1] as String;
    final nonce = base64Decode(value[2] as String);
    final mac = base64Decode(value[4] as String);
    if (!_validKeyId(id) || nonce.length != 12 || mac.length != 16) {
      throw const FormatException();
    }
    return (
      id,
      SecretBox(base64Decode(value[3] as String), nonce: nonce, mac: Mac(mac)),
    );
  }

  @override
  Future<void> write(String key, String value) =>
      _exclusive(() => _write(key, value));

  Future<void> _write(String key, String value) async {
    final keys = settings._keys;
    if (keys == null) {
      await settings.store.write(_key(key), value);
      return;
    }
    final StorageEncryptionKey secret;
    try {
      secret = await keys.currentKey(scope);
    } catch (_) {
      throw _keyUnavailable;
    }
    final clear = utf8.encode(value);
    // Keep encoded envelopes below the reader's corruption limit.
    if (clear.length > 47 * 1024 * 1024) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'Persistent record exceeds the encryption size limit.',
      );
    }
    final box = await _cipher.encrypt(
      clear,
      secretKey: secret._secret,
      aad: _aad(key, secret.id),
    );
    await settings.store.write(
      _key(key),
      jsonEncode([
        1,
        secret.id,
        base64Encode(box.nonce),
        base64Encode(box.cipherText),
        base64Encode(box.mac.bytes),
      ]),
    );
  }

  Future<Uint8List?> readBytes(String key) => _exclusive(() async {
    try {
      final backing = settings.store;
      final Uint8List? raw;
      if (backing is BinaryNetworkStore) {
        raw = await backing.readBytes(_key(key));
      } else {
        final encoded = await backing.read(_key(key));
        raw = encoded == null ? null : base64Decode(encoded);
      }
      if (raw == null || !settings.isEncrypted) return raw;
      if (raw.length < 31 || raw.length > 64 * 1024 * 1024 || raw[0] != 2) {
        throw const FormatException();
      }
      final length = raw[1];
      if (length < 1 || length > 80 || raw.length < 30 + length) {
        throw const FormatException();
      }
      final id = ascii.decode(Uint8List.sublistView(raw, 2, 2 + length));
      if (!_validKeyId(id)) throw const FormatException();
      final offset = 2 + length;
      final box = SecretBox(
        Uint8List.sublistView(raw, offset + 28),
        nonce: Uint8List.sublistView(raw, offset, offset + 12),
        mac: Mac(Uint8List.sublistView(raw, offset + 12, offset + 28)),
      );
      final secret = await _historicalKey(id);
      if (secret == null) throw _keyUnavailable;
      final result = await _cipher.decrypt(
        box,
        secretKey: secret._secret,
        aad: _binaryAad(key, id),
      );
      return result is Uint8List ? result : Uint8List.fromList(result);
    } on FormatException {
      await _reject(key);
    } on TypeError {
      await _reject(key);
    } on SecretBoxAuthenticationError {
      await _reject(key);
    }
    return null;
  });

  Future<int> writeBytes(String key, Uint8List bytes) => _exclusive(() async {
    if (bytes.length > 63 * 1024 * 1024) {
      throw const NetworkFailure(
        FailureKind.capacity,
        'Persistent record exceeds its size limit.',
      );
    }
    final keys = settings._keys;
    // JS interop can't hand WebCrypto or IndexedDB an unmodifiable Dart view.
    // Make that conversion only after crossing the persistence boundary.
    var raw = kIsWeb ? Uint8List.fromList(bytes) : bytes;
    if (keys != null) {
      final StorageEncryptionKey secret;
      try {
        secret = await keys.currentKey(scope);
      } catch (_) {
        throw _keyUnavailable;
      }
      final box = await _cipher.encrypt(
        raw,
        secretKey: secret._secret,
        aad: _binaryAad(key, secret.id),
      );
      final id = ascii.encode(secret.id);
      raw =
          (BytesBuilder(copy: false)
                ..add([2, id.length])
                ..add(id)
                ..add(box.nonce)
                ..add(box.mac.bytes)
                ..add(box.cipherText))
              .takeBytes();
    }
    final backing = settings.store;
    if (backing is BinaryNetworkStore) {
      await backing.writeBytes(_key(key), raw);
      return raw.length;
    }
    final encoded = base64Encode(raw);
    await backing.write(_key(key), encoded);
    return encoded.length;
  });

  int storedBytes(int clearLength) {
    // Reserve space for the maximum possible AES envelope and key identifier.
    final length = clearLength + (settings.isEncrypted ? 110 : 0);
    return settings.store is BinaryNetworkStore
        ? length
        : ((length + 2) ~/ 3) * 4;
  }

  List<int> _binaryAad(String key, String id) =>
      utf8.encode(jsonEncode(['network-engine.aes256gcm', 2, scope, key, id]));

  Future<({Set<String> bodies, List<String> entries, int discarded})>
  cacheInventory() async {
    final backing = settings.store;
    final hash = _digest(scope);
    final bodies = <String>{};
    final entries = <String>[];
    var discarded = 0;
    for (final physical in await backing.keys('')) {
      if (physical.startsWith(_prefix)) {
        final key = physical.substring(_prefix.length);
        if (key.startsWith('body:')) bodies.add(key);
        if (key.startsWith('entry:')) entries.add(key);
      } else if (physical.startsWith('cache:') ||
          physical.startsWith('ne1p:$hash:cache:') ||
          (settings.isEncrypted &&
              (physical.startsWith('ne1e:$hash:cache:') ||
                  physical.startsWith('ne2p:$hash:')))) {
        await backing.remove(physical);
        discarded++;
      }
    }
    return (bodies: bodies, entries: entries, discarded: discarded);
  }

  Future<StorageEncryptionKey?> _historicalKey(String id) async {
    try {
      final key = await settings._keys!.keyForId(scope, id);
      return key?.id == id ? key : null;
    } catch (_) {
      throw _keyUnavailable;
    }
  }

  List<int> _aad(String key, String id) =>
      utf8.encode(jsonEncode(['network-engine.aes256gcm', 1, scope, key, id]));

  @override
  Future<void> remove(String key) =>
      _exclusive(() => settings.store.remove(_key(key)));

  Future<void> reject(String key, {required String expected}) =>
      _exclusive(() async {
        // A completed write may have replaced the malformed value after it was read.
        if (await _read(key) == expected) await _reject(key);
      });

  Future<void> _reject(String key) async {
    onRejected();
    await settings.store.remove(_key(key));
  }

  Future<int> rewrite() async {
    if (!settings.isEncrypted) {
      throw const NetworkFailure(
        FailureKind.policy,
        'Key rotation requires encrypted persistence.',
      );
    }
    var count = 0;
    for (final key in await keys('')) {
      if (await read(key) case final value?) {
        await write(key, value);
        count++;
      }
    }
    return count;
  }

  // Old records and explicitly plaintext records cannot be authenticated.
  Future<List<String>> legacyKeys(String prefix) async => [
    ...await settings.store.keys(prefix),
    if (settings.isEncrypted)
      ...await settings.store.keys('ne1p:${_digest(scope)}:$prefix'),
  ];

  Future<int> discardLegacy(String prefix) async {
    final keys = await legacyKeys(prefix);
    for (final key in keys) {
      await settings.store.remove(key);
    }
    return keys.length;
  }
}

const _keyUnavailable = NetworkFailure(
  FailureKind.policy,
  'A required storage encryption key is unavailable.',
);
final _keyIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,80}$');
bool _validKeyId(String id) => _keyIdPattern.hasMatch(id);
String _digest(String value) =>
    hashes.sha256.convert(utf8.encode(value)).toString();
