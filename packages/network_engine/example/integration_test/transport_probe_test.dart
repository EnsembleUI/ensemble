import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:network_engine/network_engine.dart';

const probeUrl = String.fromEnvironment('NETWORK_ENGINE_PROBE_URL');
const requiredProtocol = String.fromEnvironment(
  'NETWORK_ENGINE_PROBE_PROTOCOL',
);
const expectedPin = String.fromEnvironment('NETWORK_ENGINE_PROBE_PIN');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('observes the expected negotiated protocol', (tester) async {
    final unpinned = NetworkEngine();
    try {
      final protocols = <String>{};
      for (var attempt = 0; attempt < 8; attempt++) {
        final response = await unpinned.get(probeUrl);
        if (response.protocol case final protocol?) protocols.add(protocol);
        if (protocols.contains(requiredProtocol)) break;
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      expect(protocols, contains(requiredProtocol));
    } finally {
      await unpinned.close();
    }
  }, skip: probeUrl.isEmpty || requiredProtocol.isEmpty);

  testWidgets('accepts the expected pin and rejects a mismatched public key', (
    tester,
  ) async {
    final host = Uri.parse(probeUrl).host;
    final good = NetworkEngine(
      pinPolicy: PinPolicy({
        host: {expectedPin},
      }),
    );
    final bad = NetworkEngine(
      pinPolicy: PinPolicy({
        host: {base64Encode(Uint8List(32))},
      }),
    );
    try {
      final response = await good.get(probeUrl);
      expect(response.statusCode, inInclusiveRange(200, 299));
      await expectLater(bad.get(probeUrl), throwsA(isA<NetworkFailure>()));
    } finally {
      await good.close();
      await bad.close();
    }
  }, skip: probeUrl.isEmpty || expectedPin.isEmpty);
}
