import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble/model/item_template.dart';
import 'package:ensemble/model/pull_to_refresh.dart';
import 'package:ensemble/widget/reels_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockBuildContext extends Mock implements BuildContext {}

class _RecordingAction extends EnsembleAction {
  int calls = 0;

  @override
  Future<dynamic> execute(
    BuildContext context,
    ScopeManager scopeManager,
  ) async {
    calls++;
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

ReelsView _buildView({int count = 30, int preloadPages = 0}) {
  final view = ReelsView();
  view.controller.itemKeyField = 'id';
  view.controller.prefetchThreshold = 2;
  view.controller.preloadPages = preloadPages;
  view.controller.itemTemplate = ItemTemplate(
    List.generate(count, (i) => {'id': 'item$i', 'label': 'Item $i'}),
    'item',
    {
      'Text': {'text': '\${item.label}'},
    },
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

  testWidgets('onItemChange and onEndReached fire with duplicate protection', (
    tester,
  ) async {
    final view = _buildView();
    final changes = _RecordingAction();
    final endReached = _RecordingAction();
    view.controller.onItemChange = changes;
    view.controller.onEndReached = endReached;
    view.controller.prefetchThreshold = 2;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.animateToIndex(28);
    await tester.pumpAndSettle();
    expect(changes.calls, greaterThan(0));
    expect(endReached.calls, 1);

    view.controller.animateToIndex(29);
    await tester.pumpAndSettle();
    expect(endReached.calls, 1);

    // Moving away from the threshold re-arms the event.
    view.controller.animateToIndex(25);
    await tester.pumpAndSettle();
    view.controller.animateToIndex(28);
    await tester.pumpAndSettle();
    expect(endReached.calls, 2);
  });

  testWidgets('onEndReached uses the configured prefetch threshold', (
    tester,
  ) async {
    final view = _buildView();
    final endReached = _RecordingAction();
    view.controller.onEndReached = endReached;
    view.controller.prefetchThreshold = 4;

    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    view.controller.animateToIndex(24); // 6 items remain
    await tester.pumpAndSettle();
    expect(endReached.calls, 0);

    view.controller.animateToIndex(25); // 5 remain
    await tester.pumpAndSettle();
    expect(endReached.calls, 0);

    view.controller.animateToIndex(26); // 4 remain -> fires
    await tester.pumpAndSettle();
    expect(endReached.calls, 1);

    view.controller.animateToIndex(27); // still inside the threshold
    await tester.pumpAndSettle();
    expect(endReached.calls, 1);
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
    view.controller.itemKeyField = 'id';
    view.controller.itemTemplate = ItemTemplate(
        '\${items}',
        'item',
        {
          'Text': {'text': '\${item.label}'},
        },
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

  testWidgets('preloadPages keeps one previous and one next item', (
    tester,
  ) async {
    final view = _buildView(preloadPages: 1);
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

  testWidgets('preloadPages: 3 keeps three items on each side', (
    tester,
  ) async {
    final view = _buildView(preloadPages: 3);
    await tester.pumpWidget(
      _TestUtils.wrapWithScope(SizedBox(width: 300, height: 400, child: view)),
    );
    await tester.pumpAndSettle();

    Finder item(int i) => find.text('Item $i', skipOffstage: false);
    for (var i = 0; i <= 3; i++) {
      expect(item(i), findsOneWidget);
    }
    expect(item(4), findsNothing);

    view.controller.animateToIndex(5);
    await tester.pumpAndSettle();
    expect(item(1), findsNothing);
    for (var i = 2; i <= 8; i++) {
      expect(item(i), findsOneWidget);
    }
    expect(item(9), findsNothing);
  });

  testWidgets('items inside the preload window keep their state', (
    tester,
  ) async {
    final view = _buildView(preloadPages: 3);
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

    (await rebuild()).controller.animateToIndex(3);
    await tester.pumpAndSettle();

    expect((await rebuild()).controller.currentIndex, 3);
    expect(find.text('Item 3'), findsOneWidget);

    await rebuild(currentIndex: 6);
    expect(find.text('Item 6'), findsOneWidget);
  });

  testWidgets('a list too short to swipe asks for more until it stops growing',
      (tester) async {
    final buildContext = _MockBuildContext();
    final scope =
        ScopeManager(DataContext(buildContext: buildContext), PageData());
    void setItems(int count) {
      final items =
          List.generate(count, (i) => {'id': 'item$i', 'label': 'Item $i'});
      scope.dataContext.addDataContextById('items', items);
      scope.dispatch(ModelChangeEvent(SimpleBindingSource('items'), items,
          bindingScope: scope));
    }

    setItems(1);
    final view = ReelsView();
    final endReached = _RecordingAction();
    view.controller.onEndReached = endReached;
    view.controller.itemTemplate = ItemTemplate(
        r'${items}',
        'item',
        {
          'Text': {'text': r'${item.label}'},
        },
        indexId: 'index');
    await tester.pumpWidget(
      MaterialApp(
          home: Scaffold(
              body: DataScopeWidget(scopeManager: scope, child: view))),
    );
    await tester.pumpAndSettle();
    expect(endReached.calls, 1);

    setItems(1);
    await tester.pumpAndSettle();
    expect(endReached.calls, 1, reason: 'nothing new came');

    setItems(2);
    await tester.pumpAndSettle();
    expect(endReached.calls, 2);

    setItems(10);
    await tester.pumpAndSettle();
    expect(endReached.calls, 2, reason: 'enough to swipe through');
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
