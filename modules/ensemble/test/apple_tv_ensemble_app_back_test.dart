import 'package:ensemble/ensemble_app.dart';
import 'package:ensemble/framework/tv/apple_tv.dart';
import 'package:ensemble/framework/tv/apple_tv_back_bridge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A route whose focused widget answers `goBack` with [result] and records
/// the events it saw in [seen].
Route<void> _goBackRoute(List<KeyEvent> seen, KeyEventResult result) =>
    MaterialPageRoute<void>(
      builder: (_) => Focus(
        autofocus: true,
        onKeyEvent: (_, event) {
          if (event.logicalKey != LogicalKeyboardKey.goBack) {
            return KeyEventResult.ignored;
          }
          seen.add(event);
          return result;
        },
        child: const Text('second'),
      ),
    );

Future<void> _pressMenu(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// The Navigator of the MaterialApp that EnsembleApp builds itself.
NavigatorState _ensembleNavigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find
        .descendant(
          of: find.byType(EnsembleApp),
          matching: find.byType(Navigator),
        )
        .first);

/// Builds EnsembleApp, as an app built only with Ensemble does. Its config
/// can't load in a test, so it shows its placeholder MaterialApp; that one
/// has a Navigator created after EnsembleApp started, like the real app.
Future<void> _pumpEnsembleApp(WidgetTester tester, {Widget? host}) async {
  await tester.pumpWidget(host ?? EnsembleApp());
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() {
    AppleTVBackBridge.debugUninstall();
    debugIsAppleTVOverride = null;
  });

  group('app built with Ensemble only', () {
    testWidgets('EnsembleApp installs the bridge on Apple TV', (tester) async {
      debugIsAppleTVOverride = true;
      expect(AppleTVBackBridge.debugIsInstalled, isFalse);

      await _pumpEnsembleApp(tester);

      expect(AppleTVBackBridge.debugIsInstalled, isTrue);
    });

    testWidgets('Menu reaches goBack handlers before EnsembleApp\'s Navigator',
        (tester) async {
      debugIsAppleTVOverride = true;
      await _pumpEnsembleApp(tester);
      final seen = <KeyEvent>[];
      _ensembleNavigator(tester)
          .push(_goBackRoute(seen, KeyEventResult.handled));
      await tester.pumpAndSettle();

      await _pressMenu(tester);

      // If the Navigator were asked first, it would pop the route and the
      // handler would see nothing.
      expect(seen.map((e) => e.runtimeType), [KeyDownEvent, KeyUpEvent]);
      expect(find.text('second'), findsOneWidget);
    });

    testWidgets('unhandled Menu still goes back a page', (tester) async {
      debugIsAppleTVOverride = true;
      await _pumpEnsembleApp(tester);
      final seen = <KeyEvent>[];
      _ensembleNavigator(tester)
          .push(_goBackRoute(seen, KeyEventResult.ignored));
      await tester.pumpAndSettle();

      await _pressMenu(tester);

      expect(seen, hasLength(2));
      expect(find.text('second'), findsNothing);
    });

    testWidgets('EnsembleApp does not install it outside Apple TV',
        (tester) async {
      debugIsAppleTVOverride = false;
      await _pumpEnsembleApp(tester);
      final seen = <KeyEvent>[];
      _ensembleNavigator(tester)
          .push(_goBackRoute(seen, KeyEventResult.handled));
      await tester.pumpAndSettle();

      await _pressMenu(tester);

      expect(AppleTVBackBridge.debugIsInstalled, isFalse);
      expect(seen, isEmpty);
      expect(find.text('second'), findsNothing);
    });
  });

  group('host app that shows EnsembleApp inside its own app', () {
    final hostNavigatorKey = GlobalKey<NavigatorState>();

    Widget host({required bool showEnsemble}) => MaterialApp(
          navigatorKey: hostNavigatorKey,
          home: showEnsemble ? EnsembleApp() : const Text('host home'),
        );

    testWidgets('host installs before runApp: Menu reaches goBack handlers',
        (tester) async {
      debugIsAppleTVOverride = true;
      AppleTVBackBridge.install(); // as the host's main() does
      await _pumpEnsembleApp(tester, host: host(showEnsemble: true));
      expect(AppleTVBackBridge.debugIsInstalled, isTrue);
      final seen = <KeyEvent>[];
      hostNavigatorKey.currentState!
          .push(_goBackRoute(seen, KeyEventResult.handled));
      await tester.pumpAndSettle();

      await _pressMenu(tester);

      expect(seen, hasLength(2));
      expect(find.text('second'), findsOneWidget);
    });

    testWidgets(
        'without the host call, EnsembleApp starts too late: '
        'the host Navigator handles Menu first', (tester) async {
      debugIsAppleTVOverride = true;
      // The host's Navigator exists first; Ensemble starts later (e.g. when
      // a tab opens), and installs the bridge then.
      await _pumpEnsembleApp(tester, host: host(showEnsemble: false));
      await _pumpEnsembleApp(tester, host: host(showEnsemble: true));
      expect(AppleTVBackBridge.debugIsInstalled, isTrue);
      final seen = <KeyEvent>[];
      hostNavigatorKey.currentState!
          .push(_goBackRoute(seen, KeyEventResult.handled));
      await tester.pumpAndSettle();

      await _pressMenu(tester);

      // This is why a host must call install() before runApp.
      expect(seen, isEmpty);
      expect(find.text('second'), findsNothing);
    });
  });
}
