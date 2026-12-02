import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

import 'network_engine_test.dart' show FakeTransport, response, uri;
import 'support/storage_keys.dart';

const _fresh = CachePolicy(ttl: Duration(minutes: 1));

NetworkRequest _read(
  String path, {
  CachePolicy policy = _fresh,
  String? partition,
  String? scope,
  Map<String, String> headers = const {},
}) => NetworkRequest(
  'GET',
  uri.resolve(path),
  headers: headers,
  options: RequestOptions(
    cache: policy,
    cachePartition: partition,
    authorizationScope: scope,
  ),
);

void main() {
  test(
    'persists LRU and enforces byte, entry, and private partition limits',
    () async {
      final disk = _BinaryStore();
      final settings = NetworkPersistence.encrypted(
        disk,
        namespace: 'limits',
        keys: TestStorageKeys(),
      );
      final transport = FakeTransport(
        (request, _) => response(200, request.uri.path),
      );
      const limits = PersistentCacheLimits(
        maxEntries: 2,
        maxBytes: 4096,
        maxPartitionBytes: 650,
        partitionQuotas: {'b': 900},
      );
      NetworkEngine open() => NetworkEngine(
        cachePersistence: settings,
        persistentCacheLimits: limits,
        transport: transport,
      );

      final first = open();
      await first.request(_read('/old', partition: 'a'));
      await first.request(_read('/b', partition: 'b'));
      await first.request(_read('/a', partition: 'a'));
      expect(disk.records, hasLength(4));
      expect(
        (await first.request(_read('/b', partition: 'b'))).fromCache,
        isTrue,
      );
      await first.close();

      final reopened = open();
      addTearDown(reopened.close);
      await reopened.request(_read('/c', partition: 'c'));
      expect(
        (await reopened.request(_read('/b', partition: 'b'))).fromCache,
        isTrue,
      );
      expect(
        (await reopened.request(_read('/a', partition: 'a'))).fromCache,
        isFalse,
      );
      final stats = await reopened.cacheStatistics();
      expect(stats.persistentEntries, 2);
      expect(stats.persistentBytes, lessThanOrEqualTo(4096));
      expect(stats.counters['evicted-persistent-lru'], greaterThan(0));
      expect(disk.scanCount, 2);
    },
  );

  test(
    'write pressure frees bounded space and retries the replacement',
    () async {
      final disk = _BinaryStore();
      final settings = NetworkPersistence.unencrypted(
        disk,
        namespace: 'pressure',
      );
      final engine = NetworkEngine(
        cachePersistence: settings,
        transport: FakeTransport(
          (request, _) => response(200, request.uri.path),
        ),
      );
      addTearDown(engine.close);
      await engine.request(_read('/old'));
      disk.failNextBodyWrite = true;
      await engine.request(_read('/new'));
      expect((await engine.request(_read('/new'))).fromCache, isTrue);
      expect(
        (await engine.cacheStatistics()).counters['evicted-storage-pressure'],
        1,
      );
      expect(disk.records, hasLength(2));
    },
  );

  test(
    'failed invalidation blocks affected reads until a successful retry',
    () async {
      final disk = _BinaryStore();
      final engine = NetworkEngine(
        cachePersistence: NetworkPersistence.unencrypted(
          disk,
          namespace: 'deletion-failure',
          allowSensitiveData: true,
        ),
        transport: FakeTransport((_, _) => response(200, 'data')),
      );
      addTearDown(engine.close);
      final affected = _read('/affected', partition: 'a');
      final unaffected = _read('/unaffected', partition: 'b');
      await engine.request(affected);
      await engine.request(unaffected);

      disk.failNextRemove = true;
      await expectLater(engine.invalidateCachePartition('a'), throwsStateError);
      expect((await engine.request(affected)).fromCache, isFalse);
      expect((await engine.request(unaffected)).fromCache, isTrue);

      await engine.invalidateCachePartition('a');
      expect((await engine.request(affected)).fromCache, isFalse);
      expect((await engine.request(affected)).fromCache, isTrue);
    },
  );

  test(
    'tag invalidation on reopen reads metadata and never reads bodies',
    () async {
      final disk = _BinaryStore();
      final settings = NetworkPersistence.encrypted(
        disk,
        namespace: 'metadata-index',
        keys: TestStorageKeys(),
      );
      final transport = FakeTransport((_, _) => response(200, 'value'));
      final seed = NetworkEngine(
        cachePersistence: settings,
        transport: transport,
      );
      await seed.request(
        _read(
          '/remove',
          policy: const CachePolicy(
            ttl: Duration(minutes: 1),
            tags: ['remove'],
          ),
        ),
      );
      await seed.request(_read('/keep'));
      await seed.close();

      final engine = NetworkEngine(
        cachePersistence: settings,
        transport: transport,
      );
      addTearDown(engine.close);
      await engine.invalidateCacheTags(['remove']);
      expect(disk.bodyReads, 0);
      expect((await engine.cacheStatistics()).persistentEntries, 1);
      expect((await engine.request(_read('/keep'))).fromCache, isTrue);
      expect(disk.bodyReads, 1);
      final entry = (await engine.inspectCache()).single;
      await engine.invalidateCacheKey(entry.key);
      expect((await engine.inspectCache()), isEmpty);
    },
  );

  test('reopen removes orphan payloads and corrupt index entries', () async {
    final disk = _BinaryStore();
    final keys = TestStorageKeys();
    final settings = NetworkPersistence.encrypted(
      disk,
      namespace: 'crash',
      keys: keys,
    );
    final transport = FakeTransport(
      (request, _) => response(200, request.uri.path),
    );
    final seed = NetworkEngine(
      cachePersistence: settings,
      transport: transport,
    );
    await seed.request(_read('/keep'));
    await seed.request(_read('/corrupt'));
    await seed.close();
    final second = disk.records.keys
        .where((key) => key.contains(':entry:'))
        .last;
    final body = disk.records.keys.firstWhere((key) => key.contains(':body:'));
    disk.records[second] = Uint8List.fromList([2, 0, 2]);
    disk.records['${body.split(':body:').first}:body:interrupted'] = Uint8List(
      4,
    );

    final diagnostics = <NetworkDiagnostic>[];
    final restored = NetworkEngine(
      cachePersistence: settings,
      transport: transport,
      diagnostics: diagnostics.add,
    );
    addTearDown(restored.close);
    expect((await restored.request(_read('/keep'))).fromCache, isTrue);
    expect(disk.records, hasLength(2));
    expect(
      diagnostics.any((event) => event.event == 'cache-record-rejected'),
      isTrue,
    );
    await restored.invalidateCacheNamespace('different');
    expect((await restored.inspectCache()), hasLength(1));
    await restored.invalidateCacheNamespace('crash');
    expect(disk.records, isEmpty);
  });

  test('physical retention is independent of freshness', () async {
    final disk = _BinaryStore();
    final settings = NetworkPersistence.unencrypted(
      disk,
      namespace: 'retention',
    );
    final engine = NetworkEngine(
      cachePersistence: settings,
      persistentCacheLimits: const PersistentCacheLimits(
        retention: Duration(milliseconds: 80),
      ),
      transport: FakeTransport((request, _) => response(200, request.uri.path)),
    );
    addTearDown(engine.close);
    await engine.request(
      _read('/retained', policy: const CachePolicy(ttl: Duration.zero)),
    );
    expect((await engine.cacheStatistics()).persistentEntries, 1);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(await engine.cleanupCache(maxEntries: 1), 1);
    expect(disk.records, isEmpty);
  });

  test('identity policy normalizes declared inputs without crossing credential scopes', () async {
    final adapter = FakeTransport(
      (request, _) =>
          response(200, request.headers['authorization'] ?? 'anonymous'),
    );
    final engine = NetworkEngine(
      transport: adapter,
      cacheIdentity: CacheIdentityPolicy(
        version: 'v1',
        ignoredHeaders: ['x-request-id'],
        ignoredQueryParameters: ['trace'],
        ignoreAuthorizationWithScope: true,
      ),
    );
    addTearDown(engine.close);
    NetworkRequest request(
      String token,
      String trace, {
      String? scope = 'permissions-v1',
      String partition = 'session-a',
    }) => _read(
      '/item?trace=$trace&id=7',
      partition: partition,
      scope: scope,
      headers: {'authorization': token, 'x-request-id': trace},
    );

    expect((await engine.request(request('first', '1'))).fromCache, isFalse);
    expect((await engine.request(request('rotated', '2'))).fromCache, isTrue);
    expect(
      (await engine.request(request('first', '3', scope: 'permissions-v2')))
          .fromCache,
      isFalse,
    );
    expect(
      (await engine.request(request('first', '4', partition: 'session-b')))
          .fromCache,
      isFalse,
    );
    await engine.request(request('first', '5', scope: null));
    expect(
      (await engine.request(request('rotated', '6', scope: null))).fromCache,
      isFalse,
    );
    expect(
      () => CacheIdentityPolicy(version: 'v1', ignoredHeaders: ['x-tenant-id']),
      throwsArgumentError,
    );
    expect(
      () => CacheIdentityPolicy(
        version: 'v1',
        ignoredQueryParameters: ['access_token'],
      ),
      throwsArgumentError,
    );
  });

  test(
    'Vary takes precedence over relaxed headers and wildcard is uncacheable',
    () async {
      final transport = FakeTransport(
        (request, _) => response(200, request.headers['x-view'] ?? '', {
          'vary': request.uri.path == '/wildcard' ? '*' : 'X-View',
        }),
      );
      final engine = NetworkEngine(
        transport: transport,
        cacheIdentity: CacheIdentityPolicy(
          version: 'v1',
          ignoredHeaders: ['x-view'],
        ),
      );
      addTearDown(engine.close);
      NetworkRequest variant(String value) =>
          _read('/variant', headers: {'x-view': value});
      expect((await engine.request(variant('a'))).text, 'a');
      expect((await engine.request(variant('a'))).fromCache, isTrue);
      expect((await engine.request(variant('b'))).text, 'b');
      await engine.request(_read('/wildcard'));
      expect((await engine.request(_read('/wildcard'))).fromCache, isFalse);
    },
  );

  test(
    'scoped invalidation preserves unrelated in-flight cache writes',
    () async {
      final finished = Completer<void>();
      final started = Completer<void>();
      final transport = FakeTransport((request, _) async {
        if (request.uri.path == '/other' && !started.isCompleted) {
          started.complete();
          await finished.future;
        }
        return response(200, 'value');
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      final other = _read('/other', partition: 'b');
      final pending = engine.request(other);
      await started.future;
      await engine.invalidateCachePartition('a');
      finished.complete();
      await pending;
      expect((await engine.request(other)).fromCache, isTrue);
    },
  );

  test(
    'cache-only, network-only, and stale-if-error obey origin directives',
    () async {
      var unavailable = false;
      final transport = FakeTransport((request, _) {
        if (unavailable) return response(503);
        return response(200, 'cached', {
          'cache-control': request.uri.path == '/strict'
              ? 'max-age=0, must-revalidate'
              : 'max-age=0, stale-if-error=60',
        });
      });
      final engine = NetworkEngine(transport: transport);
      addTearDown(engine.close);
      const policy = CachePolicy(
        strategy: CacheStrategy.staleIfError,
        staleFor: Duration(minutes: 1),
      );
      const cacheOnly = CachePolicy(strategy: CacheStrategy.cacheOnly);
      const networkOnly = CachePolicy(strategy: CacheStrategy.networkOnly);
      expect(
        (await engine.request(_read('/cold', policy: cacheOnly))).statusCode,
        504,
      );
      expect(transport.requests, isEmpty);
      await engine.request(_read('/temporarily-offline', policy: policy));
      await engine.request(_read('/strict', policy: policy));
      await engine.request(_read('/uncached', policy: networkOnly));
      unavailable = true;
      expect(
        (await engine.request(_read('/temporarily-offline', policy: policy)))
            .fromCache,
        isTrue,
      );
      expect(
        (await engine.request(_read('/strict', policy: policy))).statusCode,
        503,
      );
      expect(
        (await engine.request(_read('/uncached', policy: cacheOnly)))
            .statusCode,
        504,
      );
    },
  );

  test('network-first revalidates fresh entries using Last-Modified', () async {
    const lastModified = 'Mon, 17 Nov 2025 12:00:00 GMT';
    var calls = 0;
    final engine = NetworkEngine(
      transport: FakeTransport((request, _) {
        if (++calls == 1) {
          return response(200, 'cached', {
            'last-modified': lastModified,
            'x-original': 'keep',
          });
        }
        expect(request.headers['if-modified-since'], lastModified);
        return response(304, '', {'x-new': 'merged'});
      }),
    );
    addTearDown(engine.close);
    await engine.request(_read('/versioned'));
    final verified = await engine.request(
      _read(
        '/versioned',
        policy: const CachePolicy(
          strategy: CacheStrategy.networkFirst,
          ttl: Duration(minutes: 1),
        ),
      ),
    );
    expect(verified.statusCode, 200);
    expect(verified.text, 'cached');
    expect(verified.headers['x-original'], 'keep');
    expect(verified.headers['x-new'], 'merged');
    expect((await engine.cacheStatistics()).counters['revalidated'], 1);
    expect(calls, 2);
  });

  test('background refresh emits a sanitized notification only after caching changes', () async {
    var calls = 0;
    final engine = NetworkEngine(
      transport: FakeTransport(
        (_, _) => response(200, 'revision ${++calls}', {
          'cache-control': 'max-age=0',
        }),
      ),
    );
    addTearDown(engine.close);
    const policy = CachePolicy(
      strategy: CacheStrategy.staleWhileRevalidate,
      staleFor: Duration(minutes: 1),
    );
    final request = _read('/refresh', policy: policy);
    final update = engine.cacheUpdates.first;
    await engine.request(request);
    expect((await engine.request(request)).text, 'revision 1');
    expect((await update).key, (await engine.inspectCache()).single.key);
    expect((await engine.cacheStatistics()).counters['stale-served'], 1);
  });
}

class _BinaryStore implements BinaryNetworkStore {
  final records = <String, Uint8List>{};
  int bodyReads = 0, scanCount = 0;
  bool failNextBodyWrite = false, failNextRemove = false;
  @override
  Future<Uint8List?> readBytes(String key) async {
    if (key.contains(':body:')) bodyReads++;
    return records[key];
  }

  @override
  Future<void> writeBytes(String key, Uint8List bytes) async {
    if (key.contains(':body:') && failNextBodyWrite) {
      failNextBodyWrite = false;
      throw StateError('Storage capacity exceeded.');
    }
    records[key] = Uint8List.fromList(bytes);
  }

  @override
  Future<void> remove(String key) async {
    if (failNextRemove) {
      failNextRemove = false;
      throw StateError('Storage deletion failed.');
    }
    records.remove(key);
  }

  @override
  Future<List<String>> keys(String prefix) async {
    scanCount++;
    return records.keys.where((key) => key.startsWith(prefix)).toList();
  }

  @override
  Future<String?> read(String key) =>
      throw StateError('String storage was used.');
  @override
  Future<void> write(String key, String value) =>
      throw StateError('String storage was used.');
}
