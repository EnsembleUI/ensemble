@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine/network_engine.dart';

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
}
