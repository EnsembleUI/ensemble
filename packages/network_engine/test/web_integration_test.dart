@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

import 'network_engine_test.dart' show FakeTransport, response, uri;
import 'support/storage_keys.dart';

void main() {
  test('selects Fetch and persists IndexedDB records', () async {
    final engine = NetworkEngine();
    addTearDown(engine.close);
    expect(engine.transportName, 'fetch');
    expect(engine.capabilities.streamingUpload, isFalse);
    final store = await openNetworkStore(
      'network-engine-test-${DateTime.now().microsecondsSinceEpoch}',
    );
    await store.write('test:item', 'first');
    expect(await store.read('test:item'), 'first');
    expect(await store.keys('test:'), ['test:item']);
    await store.remove('test:item');
    expect(await store.read('test:item'), isNull);
  });
  test(
    'IndexedDB stores binary bytes and reloads encrypted cache records',
    () async {
      final backing = await openNetworkStore(
        'network-engine-binary-test-${DateTime.now().microsecondsSinceEpoch}',
      );
      final store = backing as BinaryNetworkStore;
      await store.writeBytes('test:bytes', Uint8List.fromList([0, 255, 41]));
      expect(await store.readBytes('test:bytes'), [0, 255, 41]);
      await store.remove('test:bytes');

      final config = NetworkPersistence.encrypted(
        store,
        namespace: 'browser-cache',
        keys: TestStorageKeys(),
      );
      final transport = FakeTransport((_, _) => response(200, 'protected'));
      final request = NetworkRequest(
        'GET',
        uri,
        options: const RequestOptions(
          cache: CachePolicy(ttl: Duration(minutes: 1)),
        ),
      );
      final seed = NetworkEngine(
        cachePersistence: config,
        transport: transport,
      );
      expect((await seed.request(request)).text, 'protected');
      await seed.close();
      final restored = NetworkEngine(
        cachePersistence: config,
        transport: transport,
        cacheMemoryBytes: 4096,
      );
      addTearDown(restored.close);
      expect((await restored.request(request)).fromCache, isTrue);
      expect((await restored.request(request)).fromCache, isTrue);
      expect(transport.requests, hasLength(1));
      final stats = await restored.cacheStatistics();
      expect(stats.persistentHits, 1);
      expect(stats.memoryHits, 1);
      await restored.invalidateCacheNamespace('browser-cache');
      expect(await store.keys(''), isEmpty);
    },
  );
}
