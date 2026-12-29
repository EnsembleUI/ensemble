import 'package:ensemble/framework/device.dart';
import 'package:ensemble/util/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Device reads portrait metrics from MediaQuery', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Utils.globalAppKey,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: const Size(390, 844),
            ),
            child: child!,
          );
        },
        home: const SizedBox.shrink(),
      ),
    );

    expect(Device().screenOrientation, Orientation.portrait.name);
    expect(Device().screenWidth, 390);
    expect(Device().screenHeight, 844);
  });

  testWidgets('Device reads landscape metrics from MediaQuery', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Utils.globalAppKey,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: const Size(844, 390),
            ),
            child: child!,
          );
        },
        home: const SizedBox.shrink(),
      ),
    );

    expect(Device().screenOrientation, Orientation.landscape.name);
    expect(Device().screenWidth, 844);
    expect(Device().screenHeight, 390);
  });

  testWidgets('Device reads the safe area of every side', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Utils.globalAppKey,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.fromLTRB(59, 1, 48, 21),
            ),
            child: child!,
          );
        },
        home: const SizedBox.shrink(),
      ),
    );

    final get = Device().getters();
    expect(
      ['Left', 'Top', 'Right', 'Bottom'].map((side) => get['safeArea$side']!()),
      [59, 1, 48, 21],
    );
  });

  testWidgets('Device reads the pixel ratio of a 1080p TV', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Utils.globalAppKey,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: const Size(960, 540),
              devicePixelRatio: 2.0,
            ),
            child: child!,
          );
        },
        home: const SizedBox.shrink(),
      ),
    );

    // Same lookup YAML uses for `device.pixelRatio`.
    expect(Device().getProperty('pixelRatio'), 2.0);
    expect(Device().getProperty('width') * Device().getProperty('pixelRatio'),
        1920);
  });
}
