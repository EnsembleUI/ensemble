import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:network_engine/network_engine.dart';
import 'package:network_engine_lab/main.dart' as lab;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('starts the Lab and initializes the platform adapter', (
    tester,
  ) async {
    lab.main();
    await tester.pumpAndSettle();
    expect(find.text('Network Engine Lab'), findsOneWidget);
    final engine = NetworkEngine();
    try {
      final expected = kIsWeb
          ? 'fetch'
          : switch (defaultTargetPlatform) {
              TargetPlatform.android => 'cronet',
              TargetPlatform.macOS || TargetPlatform.iOS => 'urlsession',
              _ => 'dart-io',
            };
      expect(engine.transportName, expected);
    } finally {
      await engine.close();
    }
  });
  testWidgets(
    'authenticates persistent cache records on the running platform',
    (_) async {
      final store = MemoryNetworkStore();
      final persistence = NetworkPersistence.encrypted(
        store,
        namespace: 'lab-secure-cache-test',
        keys: _EphemeralTestKeys(),
      );
      var sent = 0;
      final data = 'x' * 4096;
      final engine = NetworkEngine(
        cachePersistence: persistence,
        transport: HttpTransport(
          MockClient((request) async {
            sent++;
            return http.Response(request.url.path + data, 200);
          }),
          name: 'lab-fixture',
          capabilities: const TransportCapabilities(),
        ),
      );
      final first = Uri.https('example.test', '/first');
      final second = Uri.https('example.test', '/second');
      const options = RequestOptions(
        cache: CachePolicy(ttl: Duration(minutes: 1)),
      );
      try {
        await engine.request(NetworkRequest('GET', first, options: options));
        await engine.request(NetworkRequest('GET', second, options: options));
        expect(
          (await engine.request(
            NetworkRequest('GET', second, options: options),
          )).fromCache,
          isTrue,
        );
        final keys = (await store.keys(''))
            .where((key) => key.contains(':body:'))
            .toList();
        expect(keys, hasLength(2));
        await store.write(keys.last, (await store.read(keys.first))!);
        expect(
          (await engine.request(
            NetworkRequest('GET', second, options: options),
          )).text,
          '/second$data',
        );
        expect(sent, 3);
      } finally {
        await engine.close();
      }
    },
  );
}

class _EphemeralTestKeys implements StorageKeyProvider {
  final _random = Random.secure();
  final _keys = <String, StorageEncryptionKey>{};

  @override
  Future<StorageEncryptionKey> currentKey(String scope) async =>
      _keys.putIfAbsent(
        scope,
        () => StorageEncryptionKey(
          'test-key',
          List.generate(32, (_) => _random.nextInt(256)),
        ),
      );

  @override
  Future<StorageEncryptionKey?> keyForId(String scope, String id) async =>
      _keys[scope]?.id == id ? _keys[scope] : null;
}
