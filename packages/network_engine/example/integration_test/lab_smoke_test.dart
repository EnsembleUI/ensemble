import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
