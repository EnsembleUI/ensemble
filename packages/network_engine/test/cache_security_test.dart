import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

import 'network_engine_test.dart' show FakeTransport, response, uri;
import 'support/storage_keys.dart';

const _fresh = Duration(minutes: 1);
const _payload = 'private response content';
const _partition = 'account-private';

NetworkRequest _read({
  String? partition = _partition,
  String path = '/private-resource',
  Duration ttl = _fresh,
  List<String> tags = const [],
}) => NetworkRequest(
  'GET',
  uri.resolve(path),
  options: RequestOptions(
    cache: CachePolicy(ttl: ttl, tags: tags),
    cachePartition: partition,
  ),
);

NetworkRequest _offline(String partition) => NetworkRequest(
  'POST',
  uri.resolve('/private-write'),
  headers: const {'x-client-context': 'private header'},
  body: NetworkBody.bytes(utf8.encode('private request content')),
  options: RequestOptions(cachePartition: partition),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'AES-GCM conceals metadata and generates a fresh nonce on replacement',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'nonce-test',
        keys: keys,
      );
      final adapter = FakeTransport(
        (_, _) =>
            response(200, _payload, {'x-private': 'secret response header'}),
      );
      final engine = NetworkEngine(
        cachePersistence: config,
        transport: adapter,
      );
      addTearDown(engine.close);

      final request = _read(ttl: Duration.zero, tags: ['private-cache-tag']);
      await engine.request(request);
      final key = disk.bodyKeys.single;
      final first = base64Decode(disk.records[key]!);
      expect(first.first, 2);
      final offset = 2 + first[1];
      expect(first.sublist(offset, offset + 12), hasLength(12));
      expect(first.sublist(offset + 12, offset + 28), hasLength(16));
      expect(key, isNot(contains(_partition)));
      for (final part in [
        _payload,
        base64Encode(utf8.encode(_payload)),
        _partition,
        request.uri.toString(),
        'private-cache-tag',
        'secret response header',
        'x-private',
        '"created"',
      ]) {
        expect(disk.records.values.join(), isNot(contains(part)));
      }

      await engine.request(request);
      final second = base64Decode(disk.records[disk.bodyKeys.single]!);
      expect(
        second.sublist(offset, offset + 12),
        isNot(first.sublist(offset, offset + 12)),
      );
      expect(second.sublist(offset + 28), isNot(first.sublist(offset + 28)));
      expect(adapter.requests, hasLength(2));
    },
  );

  test(
    'tampering is rejected with sanitized diagnostics and a cache miss',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'tamper-test',
        keys: keys,
      );
      final events = <NetworkDiagnostic>[];
      final adapter = FakeTransport((_, _) => response(200, _payload));
      final engine = NetworkEngine(
        cachePersistence: config,
        diagnostics: events.add,
        transport: adapter,
      );
      addTearDown(engine.close);

      await engine.request(_read());
      final key = disk.bodyKeys.single;
      final envelope = base64Decode(disk.records[key]!);
      envelope[envelope.length - 1] ^= 1;
      disk.records[key] = base64Encode(envelope);

      expect((await engine.request(_read())).fromCache, isFalse);
      expect(adapter.requests, hasLength(2));
      final event = events.singleWhere(
        (event) => event.event == 'cache-record-rejected',
      );
      expect(event.transport, isNull);
      expect(event.protocol, isNull);
      expect(event.statusCode, isNull);
      expect(event.bytes, isNull);
    },
  );

  test(
    'encrypted records are bound to their key and storage purpose',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'binding-test',
        keys: keys,
      );
      final adapter = FakeTransport(
        (request, _) => response(200, request.uri.path),
      );
      final engine = NetworkEngine(
        cachePersistence: config,
        offlinePersistence: config,
        transport: adapter,
      );
      addTearDown(engine.close);

      await engine.request(_read(path: '/first'));
      final record = disk.records[disk.bodyKeys.single]!;
      await engine.request(_read(path: '/second'));
      final destination = disk.bodyKeys.last;
      disk.records[destination] = record;
      expect((await engine.request(_read(path: '/second'))).text, '/second');
      expect(adapter.requests, hasLength(3));

      await engine.enqueueOffline(
        _offline(_partition),
        idempotencyKey: 'stable',
        serverDeduplicates: true,
      );
      disk.records[disk.records.keys.last] = record;
      expect(await engine.flushOffline(), isEmpty);
      expect(adapter.requests, hasLength(3));
    },
  );

  test(
    'memory-only and two-tier cache hits bypass storage and key operations',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'tiers-test',
        keys: keys,
      );
      final adapter = FakeTransport((_, _) => response(200, _payload));
      final seed = NetworkEngine(cachePersistence: config, transport: adapter);
      await seed.request(_read());
      await seed.close();

      final engine = NetworkEngine(
        cachePersistence: config,
        cacheMemoryBytes: 8192,
        transport: FakeTransport(
          (_, _) => throw StateError('unexpected network'),
        ),
      );
      addTearDown(engine.close);
      expect((await engine.request(_read())).fromCache, isTrue);
      final readCount = disk.reads;
      final keyUses = keys.uses;
      final hit = await engine.request(_read());
      expect(identical(hit, await engine.request(_read())), isTrue);
      expect(disk.reads, readCount);
      expect(keys.uses, keyUses);
      expect(() => hit.bytes[0] = 255, throwsUnsupportedError);

      final memory = MemoryNetworkStore();
      final memoryOnly = NetworkEngine(
        cacheStore: memory,
        transport: FakeTransport((_, _) => response(200, _payload)),
      );
      addTearDown(memoryOnly.close);
      await memoryOnly.request(_read());
      expect((await memoryOnly.request(_read())).fromCache, isTrue);
      expect(await memory.keys(''), isEmpty);
    },
  );

  test('typed cache enforces LRU capacity', () async {
    final adapter = FakeTransport(
      (request, _) => response(200, request.uri.path),
    );
    final engine = NetworkEngine(cacheMemoryBytes: 500, transport: adapter);
    addTearDown(engine.close);
    await engine.request(_read(path: '/a'));
    await engine.request(_read(path: '/b'));
    expect((await engine.request(_read(path: '/b'))).fromCache, isTrue);
    expect((await engine.request(_read(path: '/a'))).fromCache, isFalse);
    expect(adapter.requests, hasLength(3));
  });

  test(
    'plaintext is explicit and private persistence requires separate consent',
    () async {
      final disk = _Disk();
      expect(() => NetworkEngine(cacheStore: disk), throwsArgumentError);
      final publicOnly = NetworkPersistence.unencrypted(
        disk,
        namespace: 'explicit',
      );
      expect(
        () => NetworkEngine(offlinePersistence: publicOnly),
        throwsArgumentError,
      );
      final engine = NetworkEngine(
        cachePersistence: publicOnly,
        transport: FakeTransport((_, _) => response(200, 'body')),
      );
      addTearDown(engine.close);

      await engine.request(_read());
      expect(disk.records, isEmpty);
      await engine.request(_read(partition: null));
      expect(
        disk.records[disk.bodyKeys.single],
        base64Encode(utf8.encode('body')),
      );

      final privateAllowed = NetworkPersistence.unencrypted(
        disk,
        namespace: 'explicit-private',
        allowSensitiveData: true,
      );
      final allowed = NetworkEngine(
        cachePersistence: privateAllowed,
        transport: FakeTransport((_, _) => response(200, 'body')),
      );
      addTearDown(allowed.close);
      await allowed.request(_read());
      expect(
        disk.metadataKeys.any(
          (key) => utf8
              .decode(base64Decode(disk.records[key]!).sublist(21))
              .contains(_partition),
        ),
        isTrue,
      );
    },
  );

  test('key failures never downgrade persistence and uncached traffic is unaffected', () async {
    final disk = _Disk();
    final keys = TestStorageKeys()..available = false;
    final config = NetworkPersistence.encrypted(
      disk,
      namespace: 'sealed-only',
      keys: keys,
    );
    final events = <NetworkDiagnostic>[];
    final engine = NetworkEngine(
      cachePersistence: config,
      offlinePersistence: config,
      diagnostics: events.add,
      transport: FakeTransport((_, _) => response(200, _payload)),
    );
    addTearDown(engine.close);

    expect((await engine.request(NetworkRequest('GET', uri))).text, _payload);
    expect(keys.uses, 0);
    expect(disk.reads, 0);
    expect((await engine.request(_read())).text, _payload);
    expect(events.any((event) => event.event == 'cache-store-error'), isTrue);
    await expectLater(
      engine.enqueueOffline(
        _offline(_partition),
        idempotencyKey: 'stable',
        serverDeduplicates: true,
      ),
      throwsA(_failure(FailureKind.policy)),
    );
    expect(disk.records, isEmpty);
  });

  test(
    'legacy cache records are discarded and old plaintext writes never replay',
    () async {
      final disk = _Disk()
        ..records['cache:old'] = '{"body":"unauthenticated"}'
        ..records['offline:old'] =
            '{"method":"POST","idempotencyKey":"legacy"}';
      final events = <NetworkDiagnostic>[];
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'legacy',
        keys: TestStorageKeys(),
      );
      final adapter = FakeTransport((_, _) => response(200, 'fresh'));
      final engine = NetworkEngine(
        cachePersistence: config,
        offlinePersistence: config,
        diagnostics: events.add,
        transport: adapter,
      );
      addTearDown(engine.close);

      expect(await engine.countLegacyOffline(), 1);
      expect(await engine.flushOffline(), isEmpty);
      expect(adapter.requests, isEmpty);
      expect((await engine.request(_read())).text, 'fresh');
      expect(disk.records.containsKey('cache:old'), isFalse);
      expect(
        events.any((event) => event.event == 'legacy-cache-discarded'),
        isTrue,
      );
      expect(await engine.discardLegacyOffline(), 1);
      expect(await engine.countLegacyOffline(), 0);
    },
  );

  test(
    'switching a namespace from plaintext discards its old cache entries',
    () async {
      final disk = _Disk();
      final plain = NetworkEngine(
        cachePersistence: NetworkPersistence.unencrypted(
          disk,
          namespace: 'upgrade',
          allowSensitiveData: true,
        ),
        transport: FakeTransport((_, _) => response(200, 'old plaintext')),
      );
      await plain.request(_read());
      final rawKey = disk.metadataKeys.single;
      expect(
        utf8.decode(base64Decode(disk.records[rawKey]!).sublist(21)),
        contains(_partition),
      );
      await plain.close();

      final encrypted = NetworkEngine(
        cachePersistence: NetworkPersistence.encrypted(
          disk,
          namespace: 'upgrade',
          keys: TestStorageKeys(),
        ),
        transport: FakeTransport(
          (_, _) => response(200, 'fresh protected response'),
        ),
      );
      addTearDown(encrypted.close);
      expect(
        (await encrypted.request(_read())).text,
        'fresh protected response',
      );
      expect(disk.records, hasLength(2));
      expect(disk.records, isNot(contains(rawKey)));
    },
  );

  test(
    'key rotation rewrites cache and offline queue without changing IDs',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'rotation',
        keys: keys,
      );
      final adapter = FakeTransport((_, _) => response(200, _payload));
      final engine = NetworkEngine(
        cachePersistence: config,
        offlinePersistence: config,
        transport: adapter,
      );
      await engine.request(_read());
      final id = await engine.enqueueOffline(
        _offline(_partition),
        idempotencyKey: 'stable',
        serverDeduplicates: true,
      );
      final storedKeys = disk.records.keys.toList();
      final cacheRecords = [disk.bodyKeys.single, disk.metadataKeys.single];
      final offlineRecord = storedKeys.singleWhere(
        (key) => key.contains(':offline:'),
      );
      String cacheKeyId(String key) {
        final bytes = base64Decode(disk.records[key]!);
        return ascii.decode(bytes.sublist(2, 2 + bytes[1]));
      }

      final oldCacheId = cacheKeyId(cacheRecords.first);
      final oldOfflineId =
          (jsonDecode(disk.records[offlineRecord]!) as List)[1] as String;
      final cacheKey = keys.rotate(config.cacheKeyScope);
      final queueKey = keys.rotate(config.offlineKeyScope);

      expect((await engine.request(_read())).fromCache, isTrue);
      expect(await engine.reencryptCache(), 1);
      expect(await engine.reencryptOffline(), 1);
      expect(disk.records.keys, storedKeys);
      for (final key in cacheRecords) {
        expect(cacheKeyId(key), cacheKey);
      }
      expect((jsonDecode(disk.records[offlineRecord]!) as List)[1], queueKey);
      expect(disk.records.values.last, isNot(contains('private-write')));
      expect(disk.records.values.last, isNot(contains('stable')));

      keys.forget(config.cacheKeyScope, oldCacheId);
      keys.forget(config.offlineKeyScope, oldOfflineId);
      await engine.close();
      final restored = NetworkEngine(
        cachePersistence: config,
        offlinePersistence: config,
        transport: adapter,
      );
      addTearDown(restored.close);
      expect((await restored.request(_read())).fromCache, isTrue);
      expect((await restored.inspectOffline()).single.id, id);
      expect((await restored.flushOffline()).single.retained, isFalse);
      expect(adapter.requests.last.headers['idempotency-key'], 'stable');
      expect(adapter.requests.last.options.cachePartition, _partition);
    },
  );

  test('partition clearing removes both cache tiers and the matching offline requests', () async {
    final disk = _Disk();
    final config = NetworkPersistence.encrypted(
      disk,
      namespace: 'session',
      keys: TestStorageKeys(),
    );
    final engine = NetworkEngine(
      cachePersistence: config,
      cacheMemoryBytes: 8192,
      offlinePersistence: config,
      transport: FakeTransport((_, _) => response(200, _payload)),
    );
    addTearDown(engine.close);

    await engine.request(_read());
    await engine.request(_read(partition: 'other'));
    for (final partition in [_partition, 'other']) {
      await engine.enqueueOffline(
        _offline(partition),
        idempotencyKey: 'same-per-user',
        serverDeduplicates: true,
      );
    }
    await engine.clearSession(_partition);

    expect((await engine.request(_read(partition: 'other'))).fromCache, isTrue);
    expect((await engine.request(_read())).fromCache, isFalse);
    expect((await engine.inspectOffline()).single.partition, 'other');
  });

  test(
    'in-flight stale refresh cannot revive an invalidated partition',
    () async {
      final disk = _Disk();
      final started = Completer<void>();
      final finish = Completer<NetworkStreamResponse>();
      final completedRefresh = Completer<void>();
      var calls = 0;
      final adapter = FakeTransport((_, _) {
        if (++calls == 2) {
          started.complete();
          return finish.future;
        }
        return response(200, _payload, {'cache-control': 'max-age=0'});
      });
      final config = NetworkPersistence.encrypted(
        disk,
        namespace: 'refresh-race',
        keys: TestStorageKeys(),
      );
      final engine = NetworkEngine(
        cachePersistence: config,
        cacheMemoryBytes: 8192,
        diagnostics: (event) {
          if (calls == 2 &&
              event.event == 'request' &&
              !completedRefresh.isCompleted) {
            completedRefresh.complete();
          }
        },
        transport: adapter,
      );
      addTearDown(engine.close);
      final stale = NetworkRequest(
        'GET',
        uri,
        options: const RequestOptions(
          cachePartition: _partition,
          cache: CachePolicy(staleFor: _fresh),
        ),
      );

      await engine.request(stale);
      expect((await engine.request(stale)).fromCache, isTrue);
      await started.future;
      await engine.invalidateCachePartition(_partition);
      finish.complete(response(200, 'background'));
      await completedRefresh.future;
      await Future<void>.delayed(Duration.zero);
      expect(disk.records, isEmpty);
    },
  );

  test('invalidation fences off a request waiting in an interceptor', () async {
    final disk = _Disk();
    final ready = Completer<void>();
    final release = Completer<void>();
    final config = NetworkPersistence.encrypted(
      disk,
      namespace: 'prepare-race',
      keys: TestStorageKeys(),
    );
    final engine = NetworkEngine(
      cachePersistence: config,
      transport: FakeTransport((_, _) => response(200, _payload)),
      interceptors: [
        (request) async {
          ready.complete();
          await release.future;
          return request;
        },
      ],
    );
    addTearDown(engine.close);

    final pending = engine.request(_read());
    await ready.future;
    await engine.clearSession(_partition);
    release.complete();
    expect((await pending).text, _payload);
    expect(disk.records, isEmpty);
  });

  test(
    'a late 304 cannot return the body from an invalidated partition',
    () async {
      final sent = Completer<void>();
      final pending = Completer<NetworkStreamResponse>();
      var calls = 0;
      final engine = NetworkEngine(
        transport: FakeTransport((request, _) {
          if (++calls == 1) return response(200, _payload, {'etag': '"v1"'});
          expect(request.headers['if-none-match'], '"v1"');
          sent.complete();
          return pending.future;
        }),
      );
      addTearDown(engine.close);
      final request = _read(ttl: Duration.zero);
      await engine.request(request);
      final revalidation = engine.request(request);
      final rejected = expectLater(
        revalidation,
        throwsA(_failure(FailureKind.cancelled)),
      );
      await sent.future;
      await engine.clearSession(_partition);
      pending.complete(response(304));
      await rejected;
    },
  );

  test(
    'session cleanup aborts active replay and drops the queued operation',
    () async {
      final disk = _Disk();
      final keys = TestStorageKeys();
      final sent = Completer<void>();
      final aborted = Completer<void>();
      final adapter = FakeTransport((_, abort) async {
        sent.complete();
        await abort;
        aborted.complete();
        return response(200);
      });
      final engine = NetworkEngine(
        transport: adapter,
        offlinePersistence: NetworkPersistence.encrypted(
          disk,
          namespace: 'offline-race',
          keys: keys,
        ),
      );
      addTearDown(engine.close);
      await engine.enqueueOffline(
        _offline(_partition),
        idempotencyKey: 'stable',
        serverDeduplicates: true,
      );
      final replay = engine.flushOffline();
      await sent.future;
      await engine.clearSession(_partition);
      await aborted.future;
      expect((await replay).single.retained, isFalse);
      expect(await engine.inspectOffline(), isEmpty);
    },
  );

  test(
    'storage platform provider uses the native bridge and refuses web fallback',
    () async {
      final provider = const PlatformStorageKeyProvider();
      const scope = 'network-engine-test-platform-provider';
      if (kIsWeb) {
        await expectLater(
          provider.currentKey(scope),
          throwsA(_failure(FailureKind.policy)),
        );
        return;
      }
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      final vault = <String, String>{};
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        final args = (call.arguments as Map).cast<String, dynamic>();
        final key = args['key'] as String;
        return switch (call.method) {
          'read' => vault[key],
          'write' => vault[key] = args['value'] as String,
          _ => throw MissingPluginException(),
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final first = await provider.currentKey(scope);
      final rotated = await provider.rotate(scope);
      expect(rotated, isNot(first.id));
      expect((await provider.keyForId(scope, first.id))?.id, first.id);
      expect((await provider.currentKey(scope)).id, rotated);
      expect(vault, hasLength(1));
      await provider.forgetRetiredKey(scope, first.id);
      expect(await provider.keyForId(scope, first.id), isNull);
    },
  );
}

Matcher _failure(FailureKind kind) =>
    isA<NetworkFailure>().having((error) => error.kind, 'kind', kind);

class _Disk implements NetworkStore {
  final records = <String, String>{};
  int reads = 0;
  Iterable<String> get metadataKeys =>
      records.keys.where((key) => key.contains(':entry:'));
  Iterable<String> get bodyKeys =>
      records.keys.where((key) => key.contains(':body:'));

  @override
  Future<List<String>> keys(String prefix) async =>
      records.keys.where((key) => key.startsWith(prefix)).toList();

  @override
  Future<String?> read(String key) async {
    reads++;
    return records[key];
  }

  @override
  Future<void> remove(String key) async => records.remove(key);

  @override
  Future<void> write(String key, String value) async => records[key] = value;
}
