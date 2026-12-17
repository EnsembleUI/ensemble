import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/extensions.dart';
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

/// Full-screen paged feed for Reels; vertical unless `direction` says horizontal.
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
        'preloadPages': (value) =>
            _controller.preloadPages = Utils.optionalInt(value, min: 0),
        'itemKeyField': (value) =>
            _controller.itemKeyField = Utils.optionalString(value),
        'direction': (value) => _controller.direction = Axis.values.from(value),
        'onItemChange': (action) => _controller.onItemChange =
            EnsembleAction.from(action, initiator: this),
        'onEndReached': (action) => _controller.onEndReached =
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
      return _setCurrentIndex(val);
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
        'animateToIndex': (int index) => _controller.animateToIndex(index),
      };

  @override
  void initChildren({List<WidgetModel>? children, Map? itemTemplate}) {
    _controller.itemTemplate = ItemTemplate.from(itemTemplate);
  }
}

class ReelsViewController extends BoxController {
  ItemTemplate? itemTemplate;
  EnsembleAction? onItemChange;
  EnsembleAction? onEndReached;
  int? prefetchThreshold;
  int? preloadPages;
  PullToRefresh? pullToRefresh;
  String? itemKeyField;
  Axis? direction;
  int currentIndex = 0;

  // The last index set from YAML, unlike [currentIndex], which follows swipes.
  int? _requestedIndex;

  ReelsViewState? _state;

  int get itemCount => _state?.itemCount ?? 0;

  void next() => _state?.nextPage();

  void previous() => _state?.previousPage();

  void animateToIndex(int index) => _state?.animateToIndex(index);
}

class ReelsViewState extends EWidgetState<ReelsView> with TemplatedWidgetState {
  // Starts on the saved item: the first item must not show before it.
  late final PageController _pageController =
      PageController(initialPage: widget._controller.currentIndex);

  List<dynamic> _data = const [];
  int _settledIndex = 0;
  bool _registered = false;
  bool _restored = false;
  bool _programmaticScroll = false;
  bool _endReachedArmed = true;

  int get itemCount => _data.length;

  @override
  void initState() {
    super.initState();
    widget._controller._state = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_registered || widget._controller.itemTemplate == null) return;
    _registered = true;
    registerItemTemplate(context, widget._controller.itemTemplate!,
        onDataChanged: _onDataChanged);
  }

  void _onDataChanged(List dataList) {
    if (!mounted) return;
    // When items before the active one are dropped, stay on the same item:
    // jump (no animation, no onItemChange) to its new index.
    final activeKey = _restored && _settledIndex < _data.length
        ? _itemKey(_settledIndex)
        : null;
    final countChanged = dataList.length != _data.length;
    setState(() {
      _data = dataList;
    });
    if (activeKey != null) {
      final newIndex = _indexOfKey(activeKey);
      if (newIndex != null && newIndex != _settledIndex) {
        _settledIndex = newIndex;
        widget._controller.currentIndex = newIndex;
        if (_pageController.hasClients) _pageController.jumpToPage(newIndex);
      }
    }
    _endReachedArmed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restorePosition();
      // For a list too short to swipe; an unchanged size means nothing is left.
      if (mounted && countChanged) _checkEndReached(_settledIndex);
    });
  }

  void _restorePosition() {
    if (!mounted || _data.isEmpty || !_pageController.hasClients) return;

    final target = widget._controller.currentIndex.clamp(0, _data.length - 1);
    if (!_restored) {
      _pageController.jumpToPage(target);
      if (target != _settledIndex) _onPageChanged(target);
      _restored = true;
      if (widget._controller.currentIndex != target) {
        widget._controller.currentIndex = target;
      }
      return;
    }

    if (target != _settledIndex && !_programmaticScroll) {
      _animateTo(target);
    }
  }

  @override
  Widget buildWidget(BuildContext context) {
    widget._controller._state = this;
    final template = widget._controller.itemTemplate;
    if (template == null) return const SizedBox.shrink();

    // Keeps this many pages built on each side of the active one.
    final preloadPages = widget._controller.preloadPages ?? 0;
    final pullToRefresh = widget._controller.pullToRefresh;
    final Widget pages = _Pages(
      controller: _pageController,
      direction: widget._controller.direction ?? Axis.vertical,
      preloadPages: preloadPages,
      onPageChanged: _onPageChanged,
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = buildWidgetForIndex(context, _data, template, index);
          return KeyedSubtree(
            key: ValueKey(_itemKey(index)),
            child: item ?? const SizedBox.shrink(),
          );
        },
        childCount: _data.length,
        // Pages keep their state (and players) when items before them are dropped.
        findChildIndexCallback: (key) =>
            key is ValueKey<String> ? _indexOfKey(key.value) : null,
      ),
    );
    return BoxWrapper(
      boxController: widget._controller,
      // Pulling down past the first page runs onPullToRefresh, as in ListView.
      widget: pullToRefresh == null
          ? pages
          : PullToRefreshContainer(
              options: pullToRefresh, contentWidget: pages),
    );
  }

  String _itemKey(int index) {
    final field = widget._controller.itemKeyField;
    if (field != null && index < _data.length) {
      final item = _data[index];
      if (item is Map && item[field] != null) return item[field].toString();
    }
    return 'index:$index';
  }

  int? _indexOfKey(String key) {
    for (var i = 0; i < _data.length; i++) {
      if (_itemKey(i) == key) return i;
    }
    return null;
  }

  void _onPageChanged(int index) {
    if (index == _settledIndex && _restored) return;
    _settledIndex = index;
    _restored = true;
    if (widget._controller.currentIndex != index) {
      widget._controller.currentIndex = index;
    }
    _executeOnItemChange(index);
    _checkEndReached(index);
  }

  void _executeOnItemChange(int index) {
    final action = widget._controller.onItemChange;
    if (action == null) return;
    ScreenController().executeAction(context, action);
  }

  void _checkEndReached(int index) {
    final action = widget._controller.onEndReached;
    if (action == null || _data.isEmpty) return;

    // prefetchThreshold is the number of items remaining, including the
    // current item. threshold: 3 fires at itemCount - 3.
    final threshold = widget._controller.prefetchThreshold ?? 2;
    final remaining = _data.length - index;
    if (remaining > threshold) {
      _endReachedArmed = true;
      return;
    }
    if (!_endReachedArmed) return;

    _endReachedArmed = false;
    ScreenController().executeAction(context, action);
  }

  void nextPage() {
    if (_data.isEmpty || !_pageController.hasClients) return;
    _animateTo((_settledIndex + 1).clamp(0, _data.length - 1));
  }

  void previousPage() {
    if (_data.isEmpty || !_pageController.hasClients) return;
    _animateTo((_settledIndex - 1).clamp(0, _data.length - 1));
  }

  void animateToIndex(int index) {
    if (_data.isEmpty || !_pageController.hasClients) return;
    _animateTo(index.clamp(0, _data.length - 1));
  }

  void _animateTo(int index) {
    if (index == _settledIndex || !_pageController.hasClients) return;

    _programmaticScroll = true;
    _pageController
        .animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    )
        .whenComplete(() {
      _programmaticScroll = false;
      if (mounted) _onPageChanged(index);
    });
  }

  @override
  void didUpdateWidget(covariant ReelsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The controller is new: stay on the page unless YAML asks for another.
    if (widget._controller._requestedIndex ==
        oldWidget._controller._requestedIndex) {
      widget._controller.currentIndex = oldWidget._controller.currentIndex;
    }

    if (!_restored || _programmaticScroll) return;
    if (widget._controller.currentIndex != _settledIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restorePosition();
      });
    }
  }

  @override
  void dispose() {
    widget._controller._state = null;
    _pageController.dispose();
    super.dispose();
  }
}

/// A [PageView] that can keep more than one page built on each side.
// TODO(flutter-upgrade): on Flutter >= 3.44 use PageView with scrollCacheExtent.
class _Pages extends StatelessWidget {
  const _Pages({
    required this.controller,
    required this.direction,
    required this.preloadPages,
    required this.onPageChanged,
    required this.delegate,
  });

  final PageController controller;
  final Axis direction;
  final int preloadPages;
  final ValueChanged<int> onPageChanged;
  final SliverChildDelegate delegate;

  @override
  Widget build(BuildContext context) {
    final axisDirection = getAxisDirectionFromAxisReverseAndDirectionality(
        context, direction, false);
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (notification.depth == 0 && metrics is PageMetrics) {
          onPageChanged(metrics.page!.round());
        }
        return false;
      },
      child: Scrollable(
        axisDirection: axisDirection,
        controller: controller,
        physics: _PagesPhysics(allowImplicitScrolling: preloadPages > 0),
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
