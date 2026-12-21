import 'dart:math';

import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble/framework/extensions.dart';
import 'package:ensemble/framework/widget/has_children.dart';
import 'package:ensemble/framework/widget/widget.dart';
import 'package:ensemble/layout/templated.dart';
import 'package:ensemble/model/item_template.dart';
import 'package:ensemble/model/pull_to_refresh.dart';
import 'package:ensemble/page_model.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble/widget/helpers/box_wrapper.dart';
import 'package:ensemble/widget/helpers/controllers.dart';
import 'package:ensemble/widget/helpers/pull_to_refresh_container.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show CacheExtentStyle;

/// Full-screen feed showing one item at a time; an item can be any widget.
/// It only owns scrolling and page identity; data, playback and UI stay in YAML.
// ignore: must_be_immutable
class ReelsView extends StatefulWidget
    with
        UpdatableContainer,
        Invokable,
        HasController<ReelsViewController, ReelsViewState> {
  static const type = 'ReelsView';

  ReelsView({Key? key}) : super(key: key);

  final ReelsViewController _controller = ReelsViewController();

  @override
  ReelsViewController get controller => _controller;

  @override
  ReelsViewState createState() => ReelsViewState();

  @override
  Map<String, Function> setters() => {
        'currentIndex': _setCurrentIndex,
        'prefetchThreshold': (value) =>
            _controller.prefetchThreshold = Utils.optionalInt(value, min: 0),
        'pullToRefresh': (value) =>
            _controller.pullToRefresh = PullToRefresh.fromMap(value, this),
        'preloadNext': (value) =>
            _controller.preloadNext = Utils.optionalInt(value, min: 0),
        'preloadPrevious': (value) =>
            _controller.preloadPrevious = Utils.optionalInt(value, min: 0),
        'direction': (value) => _controller.direction = Axis.values.from(value),
        'enableScrollGesture': (value) =>
            _controller.enableScrollGesture = Utils.optionalBool(value),
        'onItemChange': (action) => _controller.onItemChange =
            EnsembleAction.from(action, initiator: this),
        'onScrollEnd': (action) => _controller.onScrollEnd =
            EnsembleAction.from(action, initiator: this),
        'onItemLeave': (action) => _controller.onItemLeave =
            EnsembleAction.from(action, initiator: this),
      };

  void _setCurrentIndex(dynamic value) {
    final index = Utils.getInt(value, fallback: 0);
    _controller.currentIndex = index;
    _controller._requestedIndex = index;
  }

  /// Not visual: notifying would rebuild the whole item feed for nothing.
  @override
  void setProperty(dynamic prop, dynamic val) {
    if (prop == 'currentIndex') {
      _setCurrentIndex(val);
      _controller._state?._onIndexRequested();
      return;
    }
    super.setProperty(prop, val);
  }

  @override
  Map<String, Function> getters() => {
        'currentIndex': () => _controller.currentIndex,
        'itemCount': () => _controller.itemCount,
      };

  @override
  Map<String, Function> methods() => {
        'next': () => _controller.next(),
        'previous': () => _controller.previous(),
        'animateToPage': (num index) =>
            _controller.animateToPage(index.toInt()),
      };

  @override
  void initChildren({List<WidgetModel>? children, Map? itemTemplate}) {
    _controller.children = children;
    _controller.itemTemplate = ItemTemplate.from(itemTemplate);
  }
}

class ReelsViewController extends BoxController {
  List<WidgetModel>? children;
  ItemTemplate? itemTemplate;
  EnsembleAction? onItemChange;
  EnsembleAction? onScrollEnd;
  EnsembleAction? onItemLeave;
  int? prefetchThreshold;
  int? preloadNext;
  int? preloadPrevious;
  PullToRefresh? pullToRefresh;
  Axis? direction;
  bool? enableScrollGesture;
  int currentIndex = 0;

  // The last index set from YAML, unlike [currentIndex], which follows swipes.
  int? _requestedIndex;

  ReelsViewState? _state;

  int get itemCount => _state?.itemCount ?? 0;

  void next() => _state?._step(1);

  void previous() => _state?._step(-1);

  void animateToPage(int index) => _state?._navigateTo(index);
}

class ReelsViewState extends EWidgetState<ReelsView>
    with TemplatedWidgetState, HasChildren<ReelsView> {
  // Starts on the saved item: the first item must not show before it.
  late final PageController _pageController =
      PageController(initialPage: widget._controller.currentIndex);

  List<dynamic> _data = const [];
  List<String> _keys = const [];
  int _settledIndex = 0;
  // The page in view, also while scrolling; the preload window follows it.
  late final ValueNotifier<int> _pageInView =
      ValueNotifier(widget._controller.currentIndex);
  // Where a programmatic move is heading; only its final item is reported.
  int? _targetIndex;
  // The last item when the end was last checked, to notice a changed list.
  String? _checkedEnd;
  bool _registered = false;
  bool _restored = false;
  bool _scrollEndArmed = true;
  // The settled item was dragged fully off screen; coming back reports it again.
  bool _left = false;

  int get _childCount => widget._controller.children?.length ?? 0;

  // Children come before templated items, as in ListView and Carousel.
  int get itemCount => _childCount + _data.length;

  bool get _canMove => itemCount > 0 && _pageController.hasClients;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_registered) return;
    _registered = true;
    final template = widget._controller.itemTemplate;
    // Children show while the item-template data is still loading.
    _keys = _buildKeys();
    if (template == null) return _onDataChanged(const []);
    registerItemTemplate(context, template, onDataChanged: _onDataChanged);
  }

  void _onDataChanged(List dataList) {
    if (!mounted) return;
    final shownKey =
        _restored && _settledIndex < itemCount ? _keys[_settledIndex] : null;
    setState(() {
      _data = dataList;
      _keys = _buildKeys();
    });
    if (itemCount == 0) {
      // Whatever comes next is a new list: start it like the first one.
      _restored = false;
      _updateCurrentIndex(widget._controller._requestedIndex ?? 0);
    }
    final newIndex = shownKey == null ? null : _indexOfKey(shownKey);
    // Items before the shown one were added or removed: stay on that item.
    if (newIndex != null && newIndex != _settledIndex) {
      _moveSilently(newIndex);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_targetIndex == null) _restorePosition();
      // The shown item was removed and another one took its place.
      if (shownKey != null && newIndex == null && _settledIndex < itemCount) {
        _executeOnItemChange();
      }
      _checkNewEnd();
    });
  }

  void _moveSilently(int index) {
    _settledIndex = index;
    _pageInView.value = index;
    _updateCurrentIndex(index);
    // Set while jumping: a page added just now is still reported as the old last.
    _targetIndex = index;
    if (_pageController.hasClients) _pageController.jumpToPage(index);
    _targetIndex = null;
  }

  // After the frame, so a list changed together with the index comes first.
  void _onIndexRequested() => WidgetsBinding.instance
    ..addPostFrameCallback((_) => _restorePosition())
    ..ensureVisualUpdate();

  void _restorePosition() {
    if (!mounted || !_canMove) return;
    final index = widget._controller.currentIndex.clamp(0, itemCount - 1);
    if (!_restored) {
      _restored = true;
      _moveSilently(index);
    } else if (_targetIndex == null &&
        _pageController.position.isScrollingNotifier.value) {
      // A swipe wins: the request may be an earlier onItemChange coming back.
      _updateCurrentIndex(_settledIndex);
    } else {
      _navigateTo(index);
    }
  }

  @override
  Widget buildWidget(BuildContext context) {
    widget._controller._state = this;
    final pullToRefresh = widget._controller.pullToRefresh;
    final preloadNext = widget._controller.preloadNext ?? 0;
    final preloadPrevious = widget._controller.preloadPrevious ?? 0;
    final Widget pages = _Pages(
      controller: _pageController,
      direction: widget._controller.direction ?? Axis.vertical,
      preloadPages: max(preloadNext, preloadPrevious),
      enableScrollGesture: widget._controller.enableScrollGesture ?? true,
      onPageInView: (index) => _pageInView.value = index,
      onPageSettled: _onPageChanged,
      onDrag: _onDrag,
      delegate: SliverChildBuilderDelegate(
        (context, index) => KeyedSubtree(
          key: ValueKey(_keys[index]),
          child: ValueListenableBuilder<int>(
            valueListenable: _pageInView,
            child: _buildItem(context, index) ?? const SizedBox.shrink(),
            // Outside the window the item is dropped, which frees its players.
            // The pages next to the one in view stay, so a swipe never shows a blank one.
            builder: (context, page, item) =>
                index - page <= max(preloadNext, 1) &&
                        page - index <= max(preloadPrevious, 1)
                    ? item!
                    : const SizedBox.shrink(),
          ),
        ),
        childCount: itemCount,
        // Pages keep their state (and players) when items before them are dropped.
        findChildIndexCallback: (key) =>
            key is ValueKey<String> ? _indexOfKey(key.value) : null,
      ),
    );
    return BoxWrapper(
      boxController: widget._controller,
      widget: pullToRefresh == null
          ? pages
          : PullToRefreshContainer(
              options: pullToRefresh, contentWidget: pages),
    );
  }

  // An item without its own unique value is known by its position.
  Widget? _buildItem(BuildContext context, int index) => index < _childCount
      ? buildChild(widget._controller.children![index])
      : buildWidgetForIndex(context, _data, widget._controller.itemTemplate!,
          index - _childCount);

  // The item-template's key, worked out for each item like its template.
  List<String> _buildKeys() {
    final template = widget._controller.itemTemplate;
    final scope = DataScopeWidget.getScope(context)?.dataContext;
    final used = <String>{};
    return List.generate(itemCount, (index) {
      if (index < _childCount) return 'child:$index';
      final dataIndex = index - _childCount;
      final key = template?.key == null || scope == null
          ? null
          : scope
              .createChildContext(initialMap: {
                template!.name: _data[dataIndex],
                template.indexId: dataIndex,
              })
              .eval(template.key)
              ?.toString();
      return key != null && used.add(key) ? key : 'index:$index';
    });
  }

  int? _indexOfKey(String key) {
    final index = _keys.indexOf(key);
    return index < 0 ? null : index;
  }

  void _onPageChanged(int index) {
    if (_targetIndex != null || (index == _settledIndex && !_left)) return;
    _left = false;
    _settledIndex = index;
    _updateCurrentIndex(index);
    _executeOnItemChange();
    _checkScrollEnd();
  }

  // Lets other widgets' ${id.currentIndex} follow, as TabBar does for selectedIndex.
  void _updateCurrentIndex(int index) {
    widget._controller.currentIndex = index;
    final id = widget._controller.id;
    final scope = ScreenController().getScopeManager(context);
    if (id == null || scope == null) return;
    scope.dispatch(ModelChangeEvent(
        WidgetBindingSource(id, property: 'currentIndex'), index,
        bindingScope: scope));
  }

  void _onDrag(double page) {
    final action = widget._controller.onItemLeave;
    if (_left || (page - _settledIndex).abs() < 0.999) return;
    _left = true;
    if (action != null) ScreenController().executeAction(context, action);
  }

  void _executeOnItemChange() {
    final action = widget._controller.onItemChange;
    if (action == null) return;
    ScreenController().executeAction(context, action,
        event: EnsembleEvent(widget, data: {'index': _settledIndex}));
  }

  // For a list too short to swipe; the same last item means nothing was added.
  void _checkNewEnd() {
    final end = itemCount == 0 ? null : _keys.last;
    if (end == _checkedEnd) return;
    _checkedEnd = end;
    _scrollEndArmed = true;
    _checkScrollEnd();
  }

  void _checkScrollEnd() {
    final action = widget._controller.onScrollEnd;
    if (action == null || itemCount == 0) return;

    // prefetchThreshold is the number of items remaining, including the
    // current item. threshold: 3 fires at itemCount - 3.
    final threshold = widget._controller.prefetchThreshold ?? 2;
    final remaining = itemCount - _settledIndex;
    if (remaining > threshold) {
      _scrollEndArmed = true;
      return;
    }
    if (!_scrollEndArmed) return;

    _scrollEndArmed = false;
    ScreenController().executeAction(context, action);
  }

  void _step(int by) => _navigateTo((_targetIndex ?? _settledIndex) + by);

  void _navigateTo(int requested) {
    if (!_canMove) return;
    final index = requested.clamp(0, itemCount - 1);
    if (index == (_targetIndex ?? _settledIndex)) return;

    _targetIndex = index;
    _pageController
        .animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    )
        .whenComplete(() {
      if (!mounted || _targetIndex != index) return;
      _targetIndex = null;
      // A finger that stopped the animation is reported when its swipe settles.
      final page = _canMove ? _wholePage(_pageController.page) : null;
      if (page == null || _pageController.position.isScrollingNotifier.value) {
        return;
      }
      _onPageChanged(page);
    });
  }

  @override
  void didUpdateWidget(covariant ReelsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A rebuild from YAML can bring other children: treat it like a list change.
    if (!identical(
        widget._controller.children, oldWidget._controller.children)) {
      _onDataChanged(_data);
    }
    // The controller is new: stay on the page unless YAML asks for another.
    if (widget._controller._requestedIndex ==
        oldWidget._controller._requestedIndex) {
      widget._controller.currentIndex = oldWidget._controller.currentIndex;
    }

    if (widget._controller.currentIndex != _settledIndex) _onIndexRequested();
  }

  @override
  void dispose() {
    widget._controller._state = null;
    _pageController.dispose();
    _pageInView.dispose();
    super.dispose();
  }
}

// A finger catching a moving page also ends a scroll, between two pages.
int? _wholePage(double? page) =>
    page != null && (page - page.round()).abs() < 0.001 ? page.round() : null;

/// A [PageView] that can keep more than one page built on each side.
// TODO(flutter-upgrade): on Flutter >= 3.44 use PageView with scrollCacheExtent.
class _Pages extends StatelessWidget {
  const _Pages({
    required this.controller,
    required this.direction,
    required this.preloadPages,
    required this.enableScrollGesture,
    required this.onPageInView,
    required this.onPageSettled,
    required this.onDrag,
    required this.delegate,
  });

  final PageController controller;
  final Axis direction;
  final int preloadPages;
  final bool enableScrollGesture;
  final ValueChanged<int> onPageInView;
  final ValueChanged<int> onPageSettled;
  final ValueChanged<double> onDrag;
  final SliverChildDelegate delegate;

  @override
  Widget build(BuildContext context) {
    final physics = _PagesPhysics(allowImplicitScrolling: preloadPages > 0);
    final axisDirection = getAxisDirectionFromAxisReverseAndDirectionality(
        context, direction, false);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (notification.depth == 0 && metrics is PageMetrics) {
          if (notification is ScrollUpdateNotification) {
            final page = metrics.page!;
            onPageInView(page.round());
            // The snap creeps for its last pixels: this close, moving toward
            // the page, already counts as settled.
            final offPage = page - page.round();
            if (notification.dragDetails != null) {
              onDrag(page);
            } else if (offPage.abs() < 0.02 &&
                offPage * (notification.scrollDelta ?? 0) <= 0) {
              onPageSettled(page.round());
            }
          } else if (notification is ScrollEndNotification) {
            final page = _wholePage(metrics.page);
            if (page != null) onPageSettled(page);
          }
        }
        // Pull to refresh comes from the top, so it must not see sideways swipes.
        return direction == Axis.horizontal && notification.depth == 0;
      },
      child: Scrollable(
        axisDirection: axisDirection,
        controller: controller,
        // Keeps the page snapping, so locking mid-swipe still ends on a page.
        physics: enableScrollGesture
            ? physics
            : NeverScrollableScrollPhysics(parent: physics),
        scrollBehavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
        viewportBuilder: (context, position) => Viewport(
          // ignore: deprecated_member_use
          cacheExtent: preloadPages.toDouble(),
          // ignore: deprecated_member_use
          cacheExtentStyle: CacheExtentStyle.viewport,
          axisDirection: axisDirection,
          offset: position,
          slivers: [SliverFillViewport(delegate: delegate)],
        ),
      ),
    );
  }
}

/// Lets a screen reader move on to the preloaded pages, as [PageView] does.
class _PagesPhysics extends PageScrollPhysics {
  const _PagesPhysics({required this.allowImplicitScrolling, super.parent});

  @override
  final bool allowImplicitScrolling;

  @override
  _PagesPhysics applyTo(ScrollPhysics? ancestor) => _PagesPhysics(
        allowImplicitScrolling: allowImplicitScrolling,
        parent: buildParent(ancestor),
      );
}
