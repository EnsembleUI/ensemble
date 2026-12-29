import 'package:ensemble/framework/tv/apple_tv_size.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// With APPLE_TV_ANDROID_TV_SIZE on, an Apple TV app is laid out at Android
/// TV's size (half of Apple TV's 1920x1080) and scaled up 2x to fill the screen.
void main() {
  group('appleTVAndroidTVSizeEnabled', () {
    test('is off unless the variable is true', () {
      expect(appleTVAndroidTVSizeEnabled(null, null), isFalse);
      expect(appleTVAndroidTVSizeEnabled({}, {}), isFalse);
      expect(
          appleTVAndroidTVSizeEnabled(
              {appleTVAndroidTVSizeVariable: 'false'}, null),
          isFalse);
      expect(
          appleTVAndroidTVSizeEnabled({appleTVAndroidTVSizeVariable: 'yes'}, null),
          isFalse);
    });

    test('accepts true as a bool or a string, from either source', () {
      expect(
          appleTVAndroidTVSizeEnabled({appleTVAndroidTVSizeVariable: true}, null),
          isTrue);
      expect(
          appleTVAndroidTVSizeEnabled(null, {appleTVAndroidTVSizeVariable: 'TRUE'}),
          isTrue);
    });

    test('local config wins over the app environment variables', () {
      expect(
          appleTVAndroidTVSizeEnabled({appleTVAndroidTVSizeVariable: 'false'},
              {appleTVAndroidTVSizeVariable: 'true'}),
          isFalse);
    });
  });

  testWidgets('lays out at half size and fills the screen at 2x',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(left: 80, top: 60);
    addTearDown(tester.view.reset);

    late MediaQueryData inner;
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => AppleTVAndroidTVSize(child: child!),
      home: Builder(builder: (context) {
        inner = MediaQuery.of(context);
        return SizedBox.expand(key: key);
      }),
    ));

    expect(inner.size, const Size(960, 540));
    expect(inner.devicePixelRatio, 2);
    expect(inner.padding, const EdgeInsets.only(left: 40, top: 30));
    // The half-size page covers the whole screen once scaled.
    final box = tester.renderObject<RenderBox>(find.byKey(key));
    expect(box.size, const Size(960, 540));
    expect(box.localToGlobal(Offset.zero), Offset.zero);
    expect(box.localToGlobal(const Offset(960, 540)), const Offset(1920, 1080));
  });
}
