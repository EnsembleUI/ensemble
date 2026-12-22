import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble/framework/widget/view_util.dart';
import 'package:ensemble/model/item_template.dart';
import 'package:ensemble/model/pull_to_refresh.dart';
import 'package:ensemble/widget/reels_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:yaml/yaml.dart';

class _MockBuildContext extends Mock implements BuildContext {}

class _RecordingAction extends EnsembleAction {
  int calls = 0;
  dynamic data;

  @override
  Future<dynamic> execute(
    BuildContext context,
    ScopeManager scopeManager,
  ) async {
    calls++;
    data = scopeManager.dataContext.eval(r'${event.data}');
    return null;
  }
}

class _TestUtils {
  static Widget wrapWithScope(Widget widget) {
    final buildContext = _MockBuildContext();
    final scopeManager = ScopeManager(
      DataContext(buildContext: buildContext),
      PageData(),
    );
    final dataScope = DataScopeWidget(
      scopeManager: scopeManager,
      child: widget,
    );
    when(
      buildContext.dependOnInheritedWidgetOfExactType<DataScopeWidget>(),
    ).thenReturn(dataScope);
    return MaterialApp(home: Scaffold(body: dataScope));
  }
}

ReelsView _buildView({
  int count = 30,
  int preloadNext = 0,
  int preloadPrevious = 0,
}) {
  final view = ReelsView();
  view.controller.prefetchThreshold = 2;
  view.controller.preloadNext = preloadNext;
  view.controller.preloadPrevious = preloadPrevious;
  view.controller.itemTemplate = ItemTemplate(
    List.generate(count, (i) => {'id': 'item$i', 'label': 'Item $i'}),
    'item',
    {
      'Text': {'text': '\${item.label}'},
    },
    key: '\${item.id}',
    indexId: 'index',
  );
  return view;
}

void main() {
  testWidgets('renders lazily and navigates programmatically', (tester) async {
    final view = _buildView();
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Item 0'), findsOneWidget);
    expect(find.text('Item 29'), findsNothing);
    expect(find.byKey(const ValueKey('item0')), findsOneWidget);

    view.controller.next();
    await tester.pumpAndSettle();

    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('item1')), findsOneWidget);
  });

  testWidgets('native vertical drag advances the PageView', (tester) async {
    final view = _buildView();
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
    await tester.pumpAndSettle();

    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('previous returns to the prior page', (tester) async {
    final view = _buildView();
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.next();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 1);

    view.controller.previous();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 0);
    expect(find.text('Item 0'), findsOneWidget);
  });

  testWidgets('onItemChange and onScrollEnd fire with duplicate protection', (
    tester,
  ) async {
    final view = _buildView();
    final changes = _RecordingAction();
    final scrollEnd = _RecordingAction();
    view.controller.onItemChange = changes;
    view.controller.onScrollEnd = scrollEnd;
    view.controller.prefetchThreshold = 2;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.animateToPage(28);
    await tester.pumpAndSettle();
    expect(changes.calls, greaterThan(0));
    expect(scrollEnd.calls, 1);

    view.controller.animateToPage(29);
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 1);

    // Moving away from the threshold re-arms the event.
    view.controller.animateToPage(25);
    await tester.pumpAndSettle();
    view.controller.animateToPage(28);
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 2);
  });

  testWidgets('onScrollEnd uses the configured prefetch threshold', (
    tester,
  ) async {
    final view = _buildView();
    final scrollEnd = _RecordingAction();
    view.controller.onScrollEnd = scrollEnd;
    view.controller.prefetchThreshold = 4;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.animateToPage(24); // 6 items remain
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 0);

    view.controller.animateToPage(25); // 5 remain
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 0);

    view.controller.animateToPage(26); // 4 remain -> fires
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 1);

    view.controller.animateToPage(27); // still inside the threshold
    await tester.pumpAndSettle();
    expect(scrollEnd.calls, 1);
  });

  testWidgets('appending items preserves the active page', (tester) async {
    final buildContext = _MockBuildContext();
    final scope = ScopeManager(
      DataContext(buildContext: buildContext),
      PageData(),
    );
    final initial = List.generate(
      30,
      (i) => {'id': 'item$i', 'label': 'Item $i'},
    );
    scope.dataContext.addDataContextById('items', initial);

    final view = ReelsView();
    view.controller.itemTemplate = ItemTemplate(
        '\${items}',
        'item',
        {
          'Text': {'text': '\${item.label}'},
        },
        key: '\${item.id}',
        indexId: 'index');

    final dataScope = DataScopeWidget(
      scopeManager: scope,
      child: SizedBox(width: 300, height: 400, child: view),
    );
    when(
      buildContext.dependOnInheritedWidgetOfExactType<DataScopeWidget>(),
    ).thenReturn(dataScope);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: dataScope)));
    await tester.pumpAndSettle();

    view.controller.next();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);

    final appended = [
      ...initial,
      {'id': 'item30', 'label': 'Item 30'},
    ];
    scope.dataContext.addDataContextById('items', appended);
    scope.dispatch(
      ModelChangeEvent(
        SimpleBindingSource('items'),
        appended,
        bindingScope: scope,
      ),
    );
    await tester.pumpAndSettle();

    expect(view.controller.itemCount, 31);
    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('rotating the viewport preserves the active Reel',
      (tester) async {
    final view = _buildView();
    final changes = _RecordingAction();
    view.controller.onItemChange = changes;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.next();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 1);
    final callsBeforeRotate = changes.calls;

    // Same ReelsView instance, landscape constraints.
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 700, height: 300, child: view)),
    );
    await tester.pumpAndSettle();

    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);
    expect(changes.calls, callsBeforeRotate);

    // Back to portrait.
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    expect(view.controller.currentIndex, 1);
    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('preloading 1 keeps one previous and one next item', (
    tester,
  ) async {
    final view = _buildView(preloadNext: 1, preloadPrevious: 1);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Item 0', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 1', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 2', skipOffstage: false), findsNothing);

    view.controller.next();
    await tester.pumpAndSettle();
    expect(find.text('Item 0', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 1', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 2', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 3', skipOffstage: false), findsNothing);

    view.controller.next();
    await tester.pumpAndSettle();
    expect(find.text('Item 0', skipOffstage: false), findsNothing);
    expect(find.text('Item 1', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 2', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 3', skipOffstage: false), findsOneWidget);
    expect(find.text('Item 4', skipOffstage: false), findsNothing);
  });

  testWidgets('preloading 3 keeps three items on each side', (
    tester,
  ) async {
    final view = _buildView(preloadNext: 3, preloadPrevious: 3);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    Finder item(int i) => find.text('Item $i', skipOffstage: false);
    for (var i = 0; i <= 3; i++) {
      expect(item(i), findsOneWidget);
    }
    expect(item(4), findsNothing);

    view.controller.animateToPage(5);
    await tester.pumpAndSettle();
    expect(item(1), findsNothing);
    for (var i = 2; i <= 8; i++) {
      expect(item(i), findsOneWidget);
    }
    expect(item(9), findsNothing);
  });

  testWidgets('preloadNext and preloadPrevious follow the current item', (
    tester,
  ) async {
    final view = _buildView(preloadNext: 5, preloadPrevious: 3);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    Finder item(int i) => find.text('Item $i', skipOffstage: false);
    void expectBuilt(int from, int to) {
      for (var i = from - 2; i <= to + 2; i++) {
        expect(item(i), i >= from && i <= to ? findsOneWidget : findsNothing,
            reason: 'Item $i');
      }
    }

    expectBuilt(0, 5);

    view.controller.animateToPage(10);
    await tester.pumpAndSettle();
    expectBuilt(7, 15);
    final item7 = tester.element(item(7));

    view.controller.previous();
    await tester.pumpAndSettle();
    expectBuilt(6, 14);
    expect(identical(tester.element(item(7)), item7), isTrue);
  });

  testWidgets('the previous item stays built without preloadPrevious', (
    tester,
  ) async {
    final view = _buildView(preloadNext: 5);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.animateToPage(3);
    await tester.pumpAndSettle();
    expect(find.text('Item 1', skipOffstage: false), findsNothing);
    expect(find.text('Item 2', skipOffstage: false), findsOneWidget,
        reason: 'a swipe back must not show an empty page');
  });

  testWidgets('items inside the preload window keep their state', (
    tester,
  ) async {
    final view = _buildView(preloadNext: 3, preloadPrevious: 3);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    Element element(int i) =>
        tester.element(find.text('Item $i', skipOffstage: false));
    final item2 = element(2);
    final item3 = element(3);

    for (var i = 0; i < 4; i++) {
      view.controller.next();
      await tester.pumpAndSettle();
    }
    expect(view.controller.currentIndex, 4);
    expect(identical(element(2), item2), isTrue);
    expect(identical(element(3), item3), isTrue);

    view.controller.previous();
    await tester.pumpAndSettle();
    expect(identical(element(2), item2), isTrue);
  });

  testWidgets('pulling down on the first reel refreshes; later reels do not', (
    tester,
  ) async {
    final view = _buildView();
    final refresh = _RecordingAction();
    view.controller.pullToRefresh = PullToRefresh(refresh);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.byType(Scrollable), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refresh.calls, 1);
    expect(view.controller.currentIndex, 0);

    view.controller.next();
    await tester.pumpAndSettle();
    await tester.fling(find.byType(Scrollable), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refresh.calls, 1, reason: 'a pull on a later reel just goes back');
    expect(view.controller.currentIndex, 0);
  });

  testWidgets('currentIndex does not rebuild the item feed', (tester) async {
    final view = _buildView();
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    final before = tester.widget<Scrollable>(find.byType(Scrollable));
    // The storage binding writes currentIndex on every swipe.
    view.setProperty('currentIndex', 2);
    await tester.pump();

    expect(view.controller.currentIndex, 2);
    expect(
      identical(tester.widget<Scrollable>(find.byType(Scrollable)), before),
      isTrue,
      reason: 'a non-visual property must not rebuild the page feed',
    );
    expect(find.text('Item 0'), findsOneWidget);

    // Other setters still take the framework's normal path.
    view.setProperty('prefetchThreshold', 3);
    expect(view.controller.prefetchThreshold, 3);
  });

  testWidgets('a preset currentIndex restores on first build', (tester) async {
    final view = _buildView();
    // As the YAML binding supplies it after a screen rebuild.
    view.controller.currentIndex = 3;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    expect(find.text('Item 3'), findsOneWidget,
        reason: 'the first item never shows');
    await tester.pumpAndSettle();

    expect(find.text('Item 3'), findsOneWidget);
  });

  testWidgets(
      'a rebuilt ReelsView stays on its page unless YAML asks for another',
      (tester) async {
    Future<ReelsView> rebuild({int? currentIndex}) async {
      final view = _buildView();
      if (currentIndex != null) view.setProperty('currentIndex', currentIndex);
      await tester.pumpWidget(
        _TestUtils.wrapWithScope(
            SizedBox(width: 300, height: 400, child: view)),
      );
      await tester.pumpAndSettle();
      return view;
    }

    (await rebuild()).controller.animateToPage(3);
    await tester.pumpAndSettle();

    expect((await rebuild()).controller.currentIndex, 3);
    expect(find.text('Item 3'), findsOneWidget);

    await rebuild(currentIndex: 6);
    expect(find.text('Item 6'), findsOneWidget);
  });

  group('a bound list', () {
    late ScopeManager scope;
    late ReelsView view;
    late _RecordingAction changes, scrollEnd;

    void setItems(Iterable<String> ids) {
      final items = [
        for (final id in ids) {'id': id}
      ];
      scope.dataContext.addDataContextById('items', items);
      scope.dispatch(ModelChangeEvent(SimpleBindingSource('items'), items,
          bindingScope: scope));
    }

    Future<void> show(WidgetTester tester, Iterable<String> ids,
        {int? currentIndex}) async {
      scope = ScopeManager(
          DataContext(buildContext: _MockBuildContext()), PageData());
      setItems(ids);
      view = ReelsView();
      if (currentIndex != null) view.setProperty('currentIndex', currentIndex);
      view.controller
        ..onItemChange = changes = _RecordingAction()
        ..onScrollEnd = scrollEnd = _RecordingAction()
        ..itemTemplate = ItemTemplate(
            r'${items}',
            'item',
            {
              'Text': {'text': r'${item.id}'},
            },
            key: r'${item.id}',
            indexId: 'index');
      await tester.pumpWidget(
        MaterialApp(
            home: Scaffold(
                body: DataScopeWidget(scopeManager: scope, child: view))),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('too short to swipe asks for more until nothing is added',
        (tester) async {
      await show(tester, ['a']);
      expect(scrollEnd.calls, 1);
      setItems(['a']);
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 1, reason: 'nothing new came');
      setItems(['b']);
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 2, reason: 'same size, but a new item');
      setItems(['b', 'c', 'd', 'e']);
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 2, reason: 'enough to swipe through');
    });

    testWidgets('the same list again near the end does not ask twice',
        (tester) async {
      await show(tester, ['a', 'b', 'c', 'd', 'e', 'f']);
      view.controller.animateToPage(4);
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 1);
      setItems(['a', 'b', 'c', 'd', 'e', 'f']);
      await tester.pumpAndSettle();
      view.controller.animateToPage(5);
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 1);
    });

    testWidgets('a list emptied during a move reports nothing', (tester) async {
      await show(tester, ['a', 'b', 'c', 'd']);
      view.controller.animateToPage(1);
      await tester.pumpAndSettle();
      changes.calls = 0;
      view.controller.animateToPage(3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      setItems([]);
      await tester.pumpAndSettle();
      expect(changes.calls, 0);
    });

    testWidgets('stays on the shown item when others come or go',
        (tester) async {
      await show(tester, ['a', 'b', 'c', 'd']);
      view.controller.animateToPage(2);
      await tester.pumpAndSettle();
      changes.calls = 0;
      setItems(['c', 'd', 'e']);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
      setItems(['x', 'y', 'c', 'd', 'e']);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
      expect(view.controller.currentIndex, 2);
      expect(changes.calls, 0);
    });

    testWidgets('reports the item that replaces a removed one', (tester) async {
      await show(tester, ['a', 'b', 'c']);
      view.controller.animateToPage(1);
      await tester.pumpAndSettle();
      changes.calls = 0;
      setItems(['a', 'c']);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
      expect([changes.calls, changes.data['index']], [1, 1]);

      setItems(['a']);
      await tester.pumpAndSettle();
      expect(find.text('a'), findsOneWidget);
      expect([changes.calls, changes.data['index']], [2, 0]);
    });

    testWidgets('stays on the last item when one is added before it',
        (tester) async {
      await show(tester, ['a', 'b', 'c'], currentIndex: 2);
      setItems(['z', 'a', 'b', 'c']);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
      expect(view.controller.currentIndex, 3);
      expect(changes.calls, 0);
    });

    testWidgets('new items do not undo a move in progress', (tester) async {
      await show(tester, ['a', 'b', 'c', 'd']);
      view.controller.next();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      setItems(['a', 'b', 'c', 'd', 'e']);
      await tester.pumpAndSettle();
      expect(view.controller.currentIndex, 1);
      expect(changes.calls, 1);
    });

    testWidgets('survives repeated ids', (tester) async {
      await show(tester, ['a', 'b', 'a', 'c']);
      view.controller.animateToPage(3);
      await tester.pumpAndSettle();
      setItems(['z', 'a', 'b', 'a', 'c']);
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
      expect(view.controller.currentIndex, 4);
    });

    testWidgets('starts over after it was empty', (tester) async {
      await show(tester, ['a', 'b', 'c']);
      view.controller.animateToPage(2);
      await tester.pumpAndSettle();
      setItems([]);
      await tester.pumpAndSettle();
      setItems(['d', 'e', 'f']);
      await tester.pumpAndSettle();
      expect(find.text('d'), findsOneWidget);
      expect(view.controller.currentIndex, 0);
    });

    testWidgets('still updates after the widget was rebuilt', (tester) async {
      await show(tester, ['a', 'b', 'c']);
      final old = view;
      view = ReelsView()..controller.itemTemplate = old.controller.itemTemplate;
      await tester.pumpWidget(
        MaterialApp(
            home: Scaffold(
                body: DataScopeWidget(scopeManager: scope, child: view))),
      );
      setItems(['a', 'b', 'c', 'd']);
      await tester.pumpAndSettle();
      expect(view.controller.itemCount, 4);
    });

    testWidgets(
        'a saved index beyond the end shows the last item, without an event',
        (tester) async {
      await show(tester, ['a', 'b', 'c'], currentIndex: 9);
      expect(find.text('c'), findsOneWidget);
      expect(view.controller.currentIndex, 2);
      expect(changes.calls, 0);
    });
  });

  group('moving', () {
    late ReelsView view;
    late _RecordingAction changes;

    Future<void> show(WidgetTester tester) async {
      view = _buildView();
      view.controller.onItemChange = changes = _RecordingAction();
      await tester.pumpWidget(
        _TestUtils.wrapWithScope(
            SizedBox(width: 300, height: 400, child: view)),
      );
      await tester.pumpAndSettle();
    }

    final moves = <String, void Function()>{
      'animateToPage': () => view.methods()['animateToPage']!(6),
      'animateToPage a calculated number': () =>
          view.methods()['animateToPage']!(13 / 2),
      'currentIndex': () => view.setProperty('currentIndex', 6),
    };
    for (final move in moves.entries) {
      testWidgets('${move.key} shows the item and reports it once',
          (tester) async {
        await show(tester);
        move.value();
        await tester.pumpAndSettle();
        expect(find.text('Item 6'), findsOneWidget);
        expect(view.controller.currentIndex, 6);
        expect([changes.calls, changes.data['index']], [1, 6]);
      });
    }

    testWidgets('next twice in a row moves two items', (tester) async {
      await show(tester);
      view.controller.next();
      view.controller.next();
      await tester.pumpAndSettle();
      expect(view.controller.currentIndex, 2);
    });

    testWidgets('a finger that stops the animation reports where it ended',
        (tester) async {
      await show(tester);
      view.controller.animateToPage(10);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      final finger = await tester.startGesture(const Offset(150, 200));
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(view.controller.currentIndex, inExclusiveRange(0, 10));
      expect(find.text('Item ${view.controller.currentIndex}'), findsOneWidget);
      expect(changes.calls, 1);
    });

    Future<void> swipe(WidgetTester tester, {required bool back}) async {
      final finger = await tester.startGesture(const Offset(150, 350));
      for (var i = 0; i < 4; i++) {
        await finger.moveBy(const Offset(0, -70));
        await tester.pump();
      }
      if (back) {
        for (var i = 0; i < 4; i++) {
          await finger.moveBy(const Offset(0, 70));
          await tester.pump();
        }
      }
      await finger.up();
      await tester.pumpAndSettle();
    }

    testWidgets('a swipe that turns back halfway reports nothing',
        (tester) async {
      await show(tester);
      await swipe(tester, back: true);
      expect(find.text('Item 0'), findsOneWidget);
      expect([changes.calls, view.controller.currentIndex], [0, 0]);
    });

    testWidgets('a full swipe reports the new item once', (tester) async {
      await show(tester);
      await swipe(tester, back: false);
      expect(find.text('Item 1'), findsOneWidget);
      expect([changes.calls, changes.data['index']], [1, 1]);
    });

    testWidgets('a swipe that turns back near the end does not ask for more',
        (tester) async {
      await show(tester);
      final scrollEnd = view.controller.onScrollEnd = _RecordingAction();
      view.controller.animateToPage(27);
      await tester.pumpAndSettle();
      await swipe(tester, back: true);
      expect(scrollEnd.calls, 0);
      await swipe(tester, back: false);
      expect(scrollEnd.calls, 1);
    });

    testWidgets('a reel caught while moving and pulled back reports nothing',
        (tester) async {
      await show(tester);
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      await tester.fling(find.byType(Scrollable), const Offset(0, -150), 800);
      while (position.pixels < 0.6 * 400) {
        await tester.pump(const Duration(milliseconds: 8));
      }
      final finger = await tester.startGesture(const Offset(150, 200));
      await tester.pump();
      await finger.moveBy(const Offset(0, 300));
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
      expect(changes.calls, 0);
    });

    Future<TestGesture> drag(WidgetTester tester, List<double> moves) async {
      final finger = await tester.startGesture(const Offset(150, 380));
      for (final dy in moves) {
        await finger.moveBy(Offset(0, dy));
        await tester.pump();
      }
      return finger;
    }

    testWidgets('a swipe reports its item once the slide looks done',
        (tester) async {
      await show(tester);
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      final finger = await drag(tester, [-50, -100, -100]);
      await finger.up();
      await tester.pump();
      expect(changes.calls, 0);
      while (changes.calls == 0) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.isScrollingNotifier.value, isTrue);
      expect(position.pixels, greaterThan(0.98 * 400));
      expect(changes.data, {'index': 1});
      await tester.pumpAndSettle();
      expect(changes.calls, 1);
    });

    testWidgets('dragging the item off screen calls onItemLeave once',
        (tester) async {
      await show(tester);
      final leaves = view.controller.onItemLeave = _RecordingAction();
      final finger = await drag(tester, [-50, -100, -100, -100]);
      expect(leaves.calls, 0);
      await finger.moveBy(const Offset(0, -100));
      await tester.pump();
      await finger.moveBy(const Offset(0, -100));
      await tester.pump();
      expect(leaves.calls, 1);
      expect(changes.calls, 0);
      await finger.up();
      await tester.pumpAndSettle();
      expect(leaves.calls, 1);
      expect(changes.calls, 1);
    });

    testWidgets('an item dragged away and back is reported again',
        (tester) async {
      await show(tester);
      final leaves = view.controller.onItemLeave = _RecordingAction();
      final finger = await drag(tester, [-50, -200, -200, 200, 200]);
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
      expect(leaves.calls, 1);
      expect(changes.calls, 1);
      expect(changes.data, {'index': 0});
    });

    testWidgets('a flick back from just short of the next item reports only it',
        (tester) async {
      await show(tester);
      var time = Duration.zero;
      final finger = await tester.createGesture();
      await finger.down(const Offset(150, 390), timeStamp: time);
      // Just past the next item, then a slow pull back to just short of it.
      for (final (dy, ms) in [
        (-50.0, 16),
        (-100.0, 16),
        (-100.0, 16),
        (-100.0, 16),
        (-52.0, 16),
        (1.0, 8),
        (1.0, 8),
        (1.0, 8)
      ]) {
        time += Duration(milliseconds: ms);
        await finger.moveBy(Offset(0, dy), timeStamp: time);
        await tester.pump(Duration(milliseconds: ms));
      }
      await finger.up(timeStamp: time + const Duration(milliseconds: 1));
      while (tester.binding.hasScheduledFrame) {
        await tester.pump(const Duration(milliseconds: 8));
      }
      expect(find.text('Item 0'), findsOneWidget);
      expect([changes.calls, changes.data['index']], [1, 0]);
    });

    testWidgets('programmatic moves never call onItemLeave', (tester) async {
      await show(tester);
      final leaves = view.controller.onItemLeave = _RecordingAction();
      view.methods()['animateToPage']!(6);
      await tester.pumpAndSettle();
      view.methods()['next']!();
      await tester.pumpAndSettle();
      expect(leaves.calls, 0);
      expect(changes.calls, 2);
    });

    testWidgets('a late currentIndex does not undo a swipe', (tester) async {
      await show(tester);
      final finger = await tester.startGesture(const Offset(150, 350));
      await finger.moveBy(const Offset(0, -150));
      await finger.moveBy(const Offset(0, -150));
      await tester.pump();
      view.setProperty('currentIndex', 0);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsOneWidget);
      expect(view.controller.currentIndex, 1);
    });

    testWidgets('enableScrollGesture: false locks swiping, not the methods',
        (tester) async {
      await show(tester);
      view.setProperty('enableScrollGesture', false);
      await tester.pump();
      await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
      view.controller.next();
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('locking during a swipe still ends on an item', (tester) async {
      await show(tester);
      final finger = await tester.startGesture(const Offset(150, 350));
      await finger.moveBy(const Offset(0, -80));
      await finger.moveBy(const Offset(0, -80));
      await tester.pump();
      view.setProperty('enableScrollGesture', false);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(
          tester.getTopLeft(
              find.byKey(ValueKey('item${view.controller.currentIndex}'))),
          Offset.zero);
    });
  });

  testWidgets('turning the phone keeps the state of every built item',
      (tester) async {
    final view = _buildView(preloadNext: 1, preloadPrevious: 1);
    view.controller.pullToRefresh = PullToRefresh(_RecordingAction());
    await tester.pumpWidget(_TestUtils.wrapWithScope(view));
    await tester.pumpAndSettle();
    Element item(int i) =>
        tester.element(find.byKey(ValueKey('item$i'), skipOffstage: false));
    final before = [item(0), item(1)];
    view.setProperty('direction', 'horizontal');
    await tester.pumpAndSettle();
    expect([item(0), item(1)], before);
  });

  testWidgets('a ReelsView from YAML', (tester) async {
    final model = ViewUtil.buildModel(loadYaml('''
ReelsView:
  enableScrollGesture: false
  styles:
    currentIndex: 1
  item-template:
    data: \${items}
    name: item
    template:
      Text:
        text: \${item}
'''), {});
    await tester.pumpWidget(_TestUtils.wrapWithScope(Builder(
      builder: (context) {
        final scope = DataScopeWidget.getScope(context)!;
        scope.dataContext.addDataContextById('items', ['One', 'Two', 'Three']);
        return scope.buildWidget(model);
      },
    )));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('key from the YAML item-template keeps the shown item',
      (tester) async {
    late ScopeManager scope;
    final model = ViewUtil.buildModel(loadYaml(r'''
ReelsView:
  item-template:
    data: ${items}
    name: reel
    key: ${reel.id}
    template:
      Text:
        text: ${reel.id}
'''), {});
    await tester.pumpWidget(_TestUtils.wrapWithScope(Builder(
      builder: (context) {
        scope = DataScopeWidget.getScope(context)!;
        scope.dataContext.addDataContextById('items', [
          for (final id in ['a', 'b', 'c']) {'id': id}
        ]);
        return scope.buildWidget(model);
      },
    )));
    await tester.pumpAndSettle();
    final view = tester.widget<ReelsView>(find.byType(ReelsView));
    view.controller.next();
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);

    final items = [
      for (final id in ['x', 'a', 'b', 'c']) {'id': id}
    ];
    scope.dataContext.addDataContextById('items', items);
    scope.dispatch(ModelChangeEvent(SimpleBindingSource('items'), items,
        bindingScope: scope));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
    expect(view.controller.currentIndex, 2);
  });

  group('children', () {
    Future<ReelsView> showYaml(WidgetTester tester, String yaml) async {
      final model = ViewUtil.buildModel(loadYaml(yaml), {});
      await tester.pumpWidget(_TestUtils.wrapWithScope(Builder(
        builder: (context) {
          final scope = DataScopeWidget.getScope(context)!;
          scope.dataContext.addDataContextById('items', ['b', 'c']);
          return scope.buildWidget(model);
        },
      )));
      await tester.pumpAndSettle();
      return tester.widget<ReelsView>(find.byType(ReelsView));
    }

    testWidgets('work without an item-template', (tester) async {
      final view = await showYaml(tester, '''
ReelsView:
  children:
    - Text: {text: One}
    - Text: {text: Two}
''');
      expect(view.controller.itemCount, 2);
      await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
    });

    testWidgets('show before the item-template data has loaded',
        (tester) async {
      final view = await showYaml(tester, r'''
ReelsView:
  children:
    - Text: {text: header}
  item-template:
    data: ${notLoaded}
    name: item
    template:
      Text:
        text: ${item}
''');
      expect(tester.takeException(), isNull);
      expect(find.text('header'), findsOneWidget);
      expect(view.controller.itemCount, 1);
    });

    testWidgets('other widgets see currentIndex change', (tester) async {
      await showYaml(tester, r'''
Column:
  children:
    - Text:
        text: at ${reels.currentIndex}
    - ReelsView:
        id: reels
        styles:
          height: 400
        item-template:
          data: ${items}
          name: item
          template:
            Text:
              text: ${item}
''');
      expect(find.text('at 0'), findsOneWidget);
      await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
      await tester.pumpAndSettle();
      expect(find.text('at 1'), findsOneWidget);
    });

    testWidgets('other widgets follow when earlier items are dropped',
        (tester) async {
      await showYaml(tester, r'''
Column:
  children:
    - Text:
        text: at ${reels.currentIndex}
    - ReelsView:
        id: reels
        styles:
          height: 400
        item-template:
          data: ${items}
          name: item
          key: ${item}
          template:
            Text:
              text: ${item}
''');
      await tester.fling(find.byType(Scrollable), const Offset(0, -350), 1000);
      await tester.pumpAndSettle();
      expect(find.text('at 1'), findsOneWidget);
      final scope =
          DataScopeWidget.getScope(tester.element(find.byType(ReelsView)))!;
      scope.dataContext.addDataContextById('items', ['c', 'd']);
      scope.dispatch(ModelChangeEvent(SimpleBindingSource('items'), ['c', 'd'],
          bindingScope: scope));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('c'), findsOneWidget);
      expect(find.text('at 0'), findsOneWidget);
    });

    testWidgets('horizontal still lets inner scrolling reach the page',
        (tester) async {
      var inner = 0;
      final model = ViewUtil.buildModel(loadYaml(r'''
ReelsView:
  direction: horizontal
  children:
    - Column:
        scrollable: true
        children:
          - Text: {text: a}
          - Text: {text: b}
          - Text: {text: c}
          - Text: {text: d}
          - Text: {text: e}
          - Text: {text: f}
          - Text: {text: g}
          - Text: {text: h}
'''), {});
      await tester.pumpWidget(_TestUtils.wrapWithScope(
          NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.depth > 0) inner++;
          return false;
        },
        child: SizedBox(
          width: 300,
          height: 100,
          child: Builder(
            builder: (context) =>
                DataScopeWidget.getScope(context)!.buildWidget(model),
          ),
        ),
      )));
      await tester.pumpAndSettle();
      await tester.drag(find.text('a'), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(inner, greaterThan(0));
    });

    testWidgets('come before the item-template items', (tester) async {
      final view = await showYaml(tester, r'''
ReelsView:
  children:
    - Text: {text: a}
  item-template:
    data: ${items}
    name: item
    template:
      Text:
        text: ${item}
''');
      expect(view.controller.itemCount, 3);
      for (final text in ['a', 'b', 'c']) {
        expect(find.text(text), findsOneWidget);
        view.controller.next();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a short list of children asks for more', (tester) async {
      final view = ReelsView();
      final scrollEnd = _RecordingAction();
      view.controller.onScrollEnd = scrollEnd;
      view.initChildren(children: [
        ViewUtil.buildModel(loadYaml('Text: {text: Only}'), {}),
      ]);
      await tester.pumpWidget(_TestUtils.wrapWithScope(view));
      await tester.pumpAndSettle();
      expect(scrollEnd.calls, 1);
    });
  });

  testWidgets('a sideways pull does not refresh', (tester) async {
    final view = _buildView();
    final refresh = _RecordingAction();
    view.controller.direction = Axis.horizontal;
    view.controller.pullToRefresh = PullToRefresh(refresh);
    await tester.pumpWidget(_TestUtils.wrapWithScope(view));
    await tester.pumpAndSettle();
    await tester.fling(find.byType(Scrollable), const Offset(250, 0), 1000);
    await tester.pumpAndSettle();
    expect(refresh.calls, 0);
  });

  testWidgets('direction: horizontal swipes sideways', (tester) async {
    final view = _buildView();
    view.controller.direction = Axis.horizontal;
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(Scrollable), const Offset(-250, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('clamps programmatic navigation at both ends', (tester) async {
    final view = _buildView(count: 2);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.previous();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 0);

    view.controller.next();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 1);

    view.controller.next();
    await tester.pumpAndSettle();
    expect(view.controller.currentIndex, 1);
  });
}
