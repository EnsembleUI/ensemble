import 'package:flutter_test/flutter_test.dart';
import 'package:network_engine_lab/main.dart';

void main() {
  testWidgets('Lab validates the endpoint before starting', (tester) async {
    await tester.pumpWidget(const NetworkEngineLab());
    await tester.tap(find.text('Compare clients'));
    await tester.pump();
    expect(find.text('Enter an HTTP or HTTPS endpoint.'), findsOneWidget);
  });
}
