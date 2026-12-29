import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ensemble/action/haptic_action.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/cdn_asset_cache.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/extensions.dart';
import 'package:ensemble/framework/tv/apple_tv.dart';
import 'package:ensemble/framework/tv/apple_tv_cache_info_repository.dart';
import 'package:ensemble/framework/widget/colored_box_placeholder.dart';
import 'package:ensemble/framework/widget/widget.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble/widget/helpers/ColorFilter_Composite.dart';
import 'package:ensemble/widget/helpers/box_wrapper.dart';
import 'package:ensemble/widget/helpers/controllers.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:http/http.dart' as http;

class EnsembleImage extends StatefulWidget
    with Invokable, HasController<ImageController, ImageState> {
  static const type = 'Image';

  EnsembleImage({Key? key}) : super(key: key);

  final ImageController _controller = ImageController();

  @override
  get controller => _controller;

  @override
  State<StatefulWidget> createState() => ImageState();

  @override
  Map<String, Function> getters() {
    return {
      'source': () => _controller.source,
      'fit': () => _controller.fit,
      'resizedWidth': () => _controller.resizedWidth,
      'resizedHeight': () => _controller.resizedHeight,
      'blur': () => _controller.blur,
      'filterQuality': () => _controller.filterQuality?.name,
      'placeholderColor': () => _controller.placeholderColor,
      'fadeInDuration': () => _controller.fadeInDuration?.inMilliseconds,
      'fadeOutDuration': () => _controller.fadeOutDuration?.inMilliseconds,
      'colorFilter': () =>
          _controller.colorFilter?.toString() ?? 'null',
      'headers': () => _controller.headers,
    };
  }

  @override
  Map<String, Function> methods() {
    return {};
  }

  @override
  Map<String, Function> setters() {
    return {
      'cache': (value) =>
          _controller.cache = Utils.getBool(value, fallback: true),
      'source': (value) => _controller.source = value,
      'fit': (value) => _controller.fit = Utils.getBoxFit(value),
      // No upper limit: a value above 2000 used to be dropped (falling back to
      // the 800px default), which made 4K screens blurry. Images are never
      // decoded larger than their original size, so a big value is safe.
      // 0 is not a valid decode size, so it means "not set".
      'resizedWidth': (width) =>
          _controller.resizedWidth = Utils.optionalInt(width, min: 1),
      'resizedHeight': (height) =>
          _controller.resizedHeight = Utils.optionalInt(height, min: 1),
      'filterQuality': (value) =>
          _controller.filterQuality = FilterQuality.values.from(value),
      'blur': (value) => _controller.blur = Utils.optionalDouble(value, min: 0),
      'placeholderColor': (value) =>
          _controller.placeholderColor = Utils.getColor(value),
      'fadeInDuration': (value) =>
          _controller.fadeInDuration = Utils.getDurationMs(value),
      'fadeOutDuration': (value) =>
          _controller.fadeOutDuration = Utils.getDurationMs(value),
      'loadingWidget': (widget) => _controller.loadingWidget = widget,
      'fallback': (widget) => _controller.fallback = widget,
      'onTap': (funcDefinition) => _controller.onTap =
          EnsembleAction.from(funcDefinition, initiator: this),
      'onTapHaptic': (value) =>
          _controller.onTapHaptic = Utils.optionalString(value),
      'pinchToZoom': (value) =>
          _controller.pinchToZoom = Utils.optionalBool(value),
      'allowRedirect': (value) =>
          _controller.allowRedirect = Utils.getBool(value, fallback: true),
      'colorFilter': (value) => _controller.colorFilter = ColorFilterComposite.from(value),
      'headers': (value) => _controller.headers = Utils.getMap(value)
          ?.map((key, value) => MapEntry(key.toString(), value.toString())),
    };
  }
}

class ImageController extends BoxController {
  ImageController() {
    /// Image's Box need to apply an additional ClipRRect or
    /// the image will bleed through the borderRadius
    clipContent = true;
  }

  DateTime? lastModifiedCache;
  dynamic source;
  BoxFit? fit;
  Color? placeholderColor;
  dynamic loadingWidget;
  EnsembleAction? onTap;
  String? onTapHaptic;
  ColorFilterComposite? colorFilter;
  bool allowRedirect = true;

  // whether we should resize the image to this. Note that we should set either
  // resizedWidth or resizedHeight but not both so the aspect ratio is maintained
  int? resizedWidth;
  int? resizedHeight;
  // Gaussian blur sigma in logical pixels.
  double? blur;

  // How long a network image fades in once loaded, and how long its
  // placeholder fades out. Null keeps CachedNetworkImage's defaults
  // (500 ms and 1000 ms). 0 shows the image at once.
  Duration? fadeInDuration;
  Duration? fadeOutDuration;

  // How the image is sampled when drawn at a different size than its decoded
  // size. Null keeps each image type's existing default (low for network
  // images, medium for assets, files and memory images).
  FilterQuality? filterQuality;
  dynamic fallback;
  bool cache = true;
  bool? pinchToZoom;
  Map<String, String>? headers;
}

class ImageState extends EWidgetState<EnsembleImage> {
  // The CDN asset cache download this image waits for, so the same file isn't
  // also downloaded over the network. Kept so rebuilds don't restart the wait.
  String? _cdnAssetName;
  Future<io.File?>? _cdnAssetDownload;

  @override
  Widget buildWidget(BuildContext context) {
    Widget image;
    // Memory Image
    if (widget._controller.source is List<dynamic>) {
      final imageBytes = Uint8List.fromList(widget._controller.source);
      image = buildMemoryImage(imageBytes);
    } else {
      String source =
          Utils.getString(widget._controller.source?.trim(), fallback: '');
      // use the placeholder for the initial state before binding kicks in
      if (source.isEmpty) {
        return _buildEmptyPlaceholder(includeDimensions: false);
      }

      final Widget? loadingWidget = _buildLoadingWidget();
      if (isSvg()) {
        image = buildSvgImage(
          source,
          widget._controller.fit,
          loadingWidget: loadingWidget,
        );
      } else {
        image = buildNonSvgImage(
          source,
          widget._controller.fit,
          loadingWidget: loadingWidget,
        );
      }
    }

    final blur = widget._controller.blur;
    if (blur != null && blur > 0) {
      final blurred = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: image,
      );
      // Impeller fades a blur at its edges, so when the box size is known,
      // draw it 3 sigma larger on each side and clip back to the box.
      final width = widget._controller.width;
      final height = widget._controller.height;
      image = ClipRect(
        child: LayoutBuilder(builder: (context, constraints) {
          final size = constraints.isTight
              ? constraints.biggest
              : width != null && height != null
                  ? Size(width.toDouble(), height.toDouble())
                  : null;
          if (size == null) return blurred;
          return SizedBox.fromSize(
            size: size,
            child: OverflowBox(
              minWidth: size.width + blur * 6,
              maxWidth: size.width + blur * 6,
              minHeight: size.height + blur * 6,
              maxHeight: size.height + blur * 6,
              child: blurred,
            ),
          );
        }),
      );
    }

    Widget rtn = BoxWrapper(
      widget: image,
      boxController: widget._controller,
      ignoresMargin: true, // make sure the gesture don't include the margin
      ignoresDimension: true, // we apply width/height in the image already
    );
    if (widget._controller.onTap != null) {
      rtn = GestureDetector(
        child: rtn,
        onTap: () {
          if (widget._controller.onTapHaptic != null) {
            ScreenController().executeAction(
              context,
              HapticAction(
                type: widget._controller.onTapHaptic!,
                onComplete: null,
              ),
            );
          }

          ScreenController().executeAction(context, widget._controller.onTap!,
              event: EnsembleEvent(widget));
        },
      );
    }
    if (widget._controller.margin != null) {
      rtn = Padding(padding: widget._controller.margin!, child: rtn);
    }
    if (widget._controller.pinchToZoom == true) {
      rtn = PinchToZoom(child: rtn);
    }
    if (widget._controller.colorFilter?.color != null) {
        rtn = ColorFiltered(
          colorFilter: widget._controller.colorFilter!.getColorFilter()!,
          child: rtn,
        );
    }
    return rtn;
  }

  Widget _buildLocalAsset(String assetName, BoxFit? fit) {
    return Image.asset(Utils.getLocalAssetFullPath(assetName),
        width: widget._controller.width?.toDouble(),
        height: widget._controller.height?.toDouble(),
        cacheWidth: widget._controller.resizedWidth,
        cacheHeight: widget._controller.resizedHeight,
        fit: fit,
        filterQuality: widget._controller.filterQuality ?? FilterQuality.medium,
        errorBuilder: (context, error, stacktrace) => errorFallback());
  }

  /// The CDN asset cache download for [assetName], or null if it isn't a CDN
  /// asset (or the cache is unavailable, e.g. on web).
  Future<io.File?>? _pendingCdnAsset(String assetName) {
    if (assetName.isEmpty || !CdnAssetCache.instance.isEligible(assetName)) {
      return null;
    }
    if (_cdnAssetName != assetName) {
      _cdnAssetName = assetName;
      _cdnAssetDownload = CdnAssetCache.instance.resolve(assetName);
    }
    return _cdnAssetDownload;
  }

  /// Evaluate headers using DataContext
  Map<String, String>? _evaluateHeaders() {
    if (widget._controller.headers == null) {
      return null;
    }

    DataContext? dataContext = scopeManager?.dataContext;
    if (dataContext == null) {
      return widget._controller.headers;
    }

    Map<String, String> evaluatedHeaders = {};
    widget._controller.headers!.forEach((key, value) {
      evaluatedHeaders[key] = dataContext.eval(value).toString();
    });
    return evaluatedHeaders;
  }

  Future<String> fetch(String url) async {
    String str = (widget.controller.source.contains("?")) ? "&" : "?";
    final http.Response response = await http
        .get(
        Uri.parse("$url${str}timeStamp=${DateTime.now().toString()}"),
        headers: _evaluateHeaders());
    DateTime lastModifiedDateTime =
        parseHttpDate("${response.headers['last-modified']}");
    if (widget._controller.lastModifiedCache == null ||
        lastModifiedDateTime.compareTo(widget._controller.lastModifiedCache!) ==
            1) {
      widget._controller.lastModifiedCache = lastModifiedDateTime;
      await EnsembleImageCacheManager.instanceFor(
        allowRedirect: widget._controller.allowRedirect,
      ).emptyCache();
    }
    return "${widget.controller.source}${str}timeStamp=$lastModifiedDateTime";
  }

  Widget buildMemoryImage(Uint8List source) {
    if (isSvg()) {
      return SvgPicture.memory(
        source,
        width: widget._controller.width?.toDouble(),
        height: widget._controller.height?.toDouble(),
        fit: widget._controller.fit ?? BoxFit.contain,
      );
    }
    return Image.memory(
      source,
      width: widget._controller.width?.toDouble(),
      height: widget._controller.height?.toDouble(),
      fit: widget._controller.fit,
      filterQuality: widget._controller.filterQuality ?? FilterQuality.medium,
      errorBuilder: (context, error, stacktrace) => errorFallback(),
    );
  }

  Widget _buildLoadingPlaceholder({bool includeDimensions = true, Widget? loadingWidget}) {
    return loadingWidget ??
        ColoredBoxPlaceholder(
          color: widget._controller.placeholderColor,
          width: includeDimensions ? widget._controller.width?.toDouble() : null,
          height:
              includeDimensions ? widget._controller.height?.toDouble() : null,
        );
  }

  Widget _buildEmptyPlaceholder({bool includeDimensions = true}) {
    return ColoredBoxPlaceholder(
      color: widget._controller.placeholderColor,
      width: includeDimensions ? widget._controller.width?.toDouble() : null,
      height: includeDimensions ? widget._controller.height?.toDouble() : null,
    );
  }

  Widget? _buildLoadingWidget() {
    if (widget._controller.loadingWidget == null || scopeManager == null) {
      return null;
    }
    return scopeManager!
        .buildWidgetFromDefinition(widget._controller.loadingWidget);
  }

  Widget buildNonSvgImage(String source, BoxFit? fit, {Widget? loadingWidget}) {
    if (source.startsWith('https://') || source.startsWith('http://')) {
      // If the asset is available locally, then use local path
      String assetName = Utils.getAssetName(source);
      if (Utils.isAssetAvailableLocally(assetName)) {
        return _buildLocalAsset(assetName, fit);
      }
      int? cachedWidth = widget._controller.resizedWidth;
      int? cachedHeight = widget._controller.resizedHeight;

      // if user doesn't override the cache dimension, we resize all images
      // to a reasonable 800 width so loading lots of gigantic images won't crash.
      // TODO: figure out the actual dimension once so we can do min(actualWidth, 800)
      if (cachedWidth == null && cachedHeight == null) {
        cachedWidth = 800;
      }

      Widget cacheImage(String url) {
        return CachedNetworkImage(
          imageUrl: url,
          width: widget._controller.width?.toDouble(),
          height: widget._controller.height?.toDouble(),
          fit: fit,
          // we auto resize and cap these values so loading lots of
          // gigantic images won't run out of memory
          memCacheWidth: cachedWidth,
          memCacheHeight: cachedHeight,
          filterQuality: widget._controller.filterQuality ?? FilterQuality.low,
          fadeInDuration: widget._controller.fadeInDuration ??
              const Duration(milliseconds: 500),
          fadeOutDuration: widget._controller.fadeOutDuration ??
              const Duration(milliseconds: 1000),
          cacheManager: EnsembleImageCacheManager.instanceFor(
            allowRedirect: widget._controller.allowRedirect,
          ),
          errorWidget: (context, error, stacktrace) => errorFallback(),
          placeholder: (context, url) => _buildLoadingPlaceholder(loadingWidget: loadingWidget),
          httpHeaders: _evaluateHeaders(),
        );
      }

      Widget networkImage() {
        if (widget.controller.cache) {
          return cacheImage(widget._controller.source);
        }
        return FutureBuilder(
            future: fetch(widget.controller.source),
            initialData: widget._controller.source,
            builder: (context, AsyncSnapshot snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasData) {
                  return cacheImage(snapshot.data!);
                } else {
                  return cacheImage(widget.controller.source);
                }
              } else {
                return _buildLoadingPlaceholder(loadingWidget: loadingWidget);
              }
            });
      }

      // A CDN asset that isn't cached yet is being downloaded into the CDN
      // asset cache (started by isAssetAvailableLocally). Wait for that
      // download rather than fetching the same file again over the network.
      final cdnDownload = _pendingCdnAsset(assetName);
      if (cdnDownload != null) {
        return FutureBuilder<io.File?>(
          future: cdnDownload,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _buildLoadingPlaceholder(loadingWidget: loadingWidget);
            }
            if (snapshot.data != null) {
              return _buildLocalAsset(assetName, fit);
            }
            // The CDN download failed: load from the network as before.
            return networkImage();
          },
        );
      }

      return networkImage();
    } else if (Utils.isMemoryPath(widget._controller.source)) {
      return kIsWeb
          ? Image.network(widget._controller.source,
              width: widget._controller.width?.toDouble(),
              height: widget._controller.height?.toDouble(),
              fit: fit,
              filterQuality:
                  widget._controller.filterQuality ?? FilterQuality.medium,
              errorBuilder: (context, error, stacktrace) => errorFallback())
          : Image.file(io.File(widget._controller.source),
              width: widget._controller.width?.toDouble(),
              height: widget._controller.height?.toDouble(),
              fit: fit,
              filterQuality:
                  widget._controller.filterQuality ?? FilterQuality.medium,
              errorBuilder: (context, error, stacktrace) => errorFallback());
    } else {
      // user might use env variables to switch between remote and local images.
      // Assets might have additional token e.g. my-image.png?x=2343
      // so we need to strip them out
      return Image.asset(Utils.getLocalAssetFullPath(widget._controller.source),
          width: widget._controller.width?.toDouble(),
          height: widget._controller.height?.toDouble(),
          cacheWidth: widget._controller.resizedWidth,
          cacheHeight: widget._controller.resizedHeight,
          fit: fit,
          filterQuality:
              widget._controller.filterQuality ?? FilterQuality.medium,
          errorBuilder: (context, error, stacktrace) => errorFallback());
    }
  }

  Widget buildSvgImage(String source, BoxFit? fit, {Widget? loadingWidget}) {
    // If the source starts with '<svg', treat it as inline SVG content
    if (source.trim().toLowerCase().startsWith('<svg')) {
      return SvgPicture.string(
        source,
        width: widget._controller.width?.toDouble(),
        height: widget._controller.height?.toDouble(),
        fit: fit ?? BoxFit.contain,
      );
    }

    // if is URL
    if (source.startsWith('https://') || source.startsWith('http://')) {
      // If the asset is available locally, then use local path
      String assetName = Utils.getAssetName(source);
      if (Utils.isAssetAvailableLocally(assetName)) {
        return SvgPicture.asset(Utils.getLocalAssetFullPath(assetName),
            width: widget._controller.width?.toDouble(),
            height: widget._controller.height?.toDouble(),
            fit: fit ?? BoxFit.contain);
      }
      return SvgPicture.network(
        widget._controller.source,
        width: widget._controller.width?.toDouble(),
        height: widget._controller.height?.toDouble(),
        fit: fit ?? BoxFit.contain,
        placeholderBuilder: (_) => _buildLoadingPlaceholder(loadingWidget: loadingWidget),
        errorBuilder: (_, __, ___) => errorFallback(),
        httpClient: widget._controller.allowRedirect
            ? null
            : RedirectBlockingHttpClient(),
        headers: _evaluateHeaders(),
      );
    }
    // attempt local assets
    return SvgPicture.asset(
        Utils.getLocalAssetFullPath(widget._controller.source),
        width: widget._controller.width?.toDouble(),
        height: widget._controller.height?.toDouble(),
        fit: fit ?? BoxFit.contain);
  }

  bool isSvg() {
    // Bytes Image
    if (widget._controller.source is List<dynamic>) {
      final Uint8List imageBytes =
          Uint8List.fromList(widget._controller.source);

      return imageBytes.length >= 5 &&
          imageBytes[0] == 0x3C &&
          imageBytes[1] == 0x3F &&
          imageBytes[2] == 0x78 &&
          imageBytes[3] == 0x6D &&
          imageBytes[4] == 0x6C;
    } else if (widget._controller.source is String) {
      // Check for inline SVG content
      if (widget._controller.source.trim().toLowerCase().startsWith('<svg')) {
        return true;
      }
      // cheap check for extension
      Uri uri;
      try {
        uri = Uri.parse(widget._controller.source);
        if (uri.path.toLowerCase().endsWith("svg")) {
          return true;
        }
      } catch (e) {
        // ignore
      }

      // String path image
      final mimeType = lookupMimeType(widget._controller.source);
      return mimeType?.contains('svg') == true;
    }
    return false;
  }

  /// display if the image cannot be loaded
  Widget errorFallback() {
    Widget fallbackWidget;
    if (scopeManager != null && widget._controller.fallback != null) {
      fallbackWidget =
          scopeManager!.buildWidgetFromDefinition(widget._controller.fallback);
    } else {
      fallbackWidget = Image.asset('assets/images/img_placeholder.png',
          package: 'ensemble', fit: BoxFit.cover);
    }

    // image dimensions (if specified) don't apply to the fallback widget,
    // so we wrap it inside a SizeBox and center for better UX
    if (widget._controller.width != null || widget._controller.height != null) {
      fallbackWidget = SizedBox(
          width: widget._controller.width?.toDouble(),
          height: widget._controller.height?.toDouble(),
          child: Center(child: fallbackWidget));
    }
    return fallbackWidget;
  }

}

/// Configuration for image caching behavior.
/// Can be set at app level via theme.yaml:
/// ```yaml
/// App:
///   imageCache:
///     stalePeriodMinutes: 10080  # 7 days
///     maxObjects: 500
/// ```
class ImageCacheConfig {
  static final ImageCacheConfig _instance = ImageCacheConfig._internal();

  factory ImageCacheConfig() => _instance;

  ImageCacheConfig._internal();

  // Default values - 15 minutes stale period, 50 objects max
  static const int defaultStalePeriodMinutes = 15;
  static const int defaultMaxObjects = 50;

  int _stalePeriodMinutes = defaultStalePeriodMinutes;
  int _maxObjects = defaultMaxObjects;
  bool _initialized = false;

  /// Gets the configured stale period in minutes
  int get stalePeriodMinutes => _stalePeriodMinutes;

  /// Gets the configured max number of cached objects
  int get maxObjects => _maxObjects;

  /// Whether the cache config has been explicitly initialized
  bool get isInitialized => _initialized;

  /// Configure the image cache settings.
  /// Called from theme loader when parsing App.imageCache settings.
  void configure({int? stalePeriodMinutes, int? maxObjects}) {
    if (stalePeriodMinutes != null && stalePeriodMinutes > 0) {
      _stalePeriodMinutes = stalePeriodMinutes;
    }
    if (maxObjects != null && maxObjects > 0) {
      _maxObjects = maxObjects;
    }
    _initialized = true;

    // Reinitialize the cache manager with new settings
    EnsembleImageCacheManager._reinitialize();
  }

  /// Reset to default values (useful for testing)
  void reset() {
    _stalePeriodMinutes = defaultStalePeriodMinutes;
    _maxObjects = defaultMaxObjects;
    _initialized = false;
    EnsembleImageCacheManager._reinitialize();
  }
}

class EnsembleImageCacheManager {
  static const key = 'ensembleImageCacheKey';

  static final Map<bool, CacheManager> _instances = {};

  static CacheManager get instance => instanceFor();

  /// For image widgets that get no cache manager from their caller. Null
  /// keeps the package default; on Apple TV that default can't open its
  /// database, so [instance] is used there.
  static BaseCacheManager? get forPlatform => isAppleTV ? instance : null;

  static CacheManager instanceFor({bool allowRedirect = true}) {
    return _instances.putIfAbsent(
      allowRedirect,
      () => _createCacheManager(allowRedirect: allowRedirect),
    );
  }

  static CacheManager _createCacheManager({required bool allowRedirect}) {
    final config = ImageCacheConfig();
    final cacheKey = allowRedirect ? key : '${key}_no_redirect';
    final stalePeriod = Duration(minutes: config.stalePeriodMinutes);
    // Same as the package default when redirects are allowed.
    final fileService = allowRedirect
        ? HttpFileService()
        : HttpFileService(httpClient: RedirectBlockingHttpClient());
    // Config's repo can't be passed as null (non-null in its stub), so the
    // package default is selected by leaving the argument out.
    final repo = AppleTVCacheInfoRepository.forPlatform(cacheKey);
    return CacheManager(repo == null
        ? Config(
            cacheKey,
            stalePeriod: stalePeriod,
            maxNrOfCacheObjects: config.maxObjects,
            fileService: fileService,
          )
        : Config(
            cacheKey,
            stalePeriod: stalePeriod,
            maxNrOfCacheObjects: config.maxObjects,
            fileService: fileService,
            repo: repo,
          ));
  }

  /// Reinitialize the cache manager with current config settings.
  /// Called when ImageCacheConfig.configure() is called.
  static void _reinitialize() {
    _instances.clear();
  }
}

class RedirectBlockingHttpClient extends http.BaseClient {
  RedirectBlockingHttpClient({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.followRedirects = false;
    request.maxRedirects = 0;

    final response = await _client.send(request);
    if (response.statusCode >= 300 && response.statusCode < 400) {
      await response.stream.drain();
      throw http.ClientException(
        'Redirects are not allowed for ${request.url}',
        request.url,
      );
    }

    return response;
  }

  @override
  void close() {
    _client.close();
  }
}

class PinchToZoom extends StatefulWidget {
  static const Duration defaultResetDuration = Duration(milliseconds: 200);

  const PinchToZoom({
    required this.child,
    this.resetDuration = defaultResetDuration,
    this.resetCurve = Curves.ease,
    this.boundaryMargin = EdgeInsets.zero,
    this.clipBehavior = Clip.none,
    this.minScale = 0.8,
    this.maxScale = 8,
    this.useOverlay = true,
    this.maxOverlayOpacity = 0.5,
    this.overlayColor = Colors.black,
    super.key,
  })  : assert(minScale > 0),
        assert(maxScale > 0),
        assert(maxScale >= minScale);

  final Widget child;
  final Clip clipBehavior;
  final double maxScale;
  final double minScale;
  final Duration resetDuration;
  final Curve resetCurve;
  final EdgeInsets boundaryMargin;
  final bool useOverlay;
  final double maxOverlayOpacity;
  final Color overlayColor;

  @override
  State<PinchToZoom> createState() => _PinchToZoomState();
}

class _PinchToZoomState extends State<PinchToZoom>
    with TickerProviderStateMixin {
  late TransformationController controller;
  late AnimationController animationController;
  Animation<Matrix4>? animation;
  OverlayEntry? entry;
  List<OverlayEntry> overlayEntries = [];
  double scale = 1;
  static const fingersRequiredToPinch = 2;

  @override
  void initState() {
    super.initState();

    controller = TransformationController();
    animationController = AnimationController(
      vsync: this,
      duration: widget.resetDuration,
    )
      ..addListener(
        () => controller.value = animation!.value,
      )
      ..addStatusListener(
        (status) {
          if (status == AnimationStatus.completed && widget.useOverlay) {
            Future.delayed(const Duration(milliseconds: 100), removeOverlay);
          }
        },
      );
  }

  @override
  void dispose() {
    controller.dispose();
    animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildWidget(widget.child);

  void resetAnimation() {
    if (mounted) {
      animation = Matrix4Tween(begin: controller.value, end: Matrix4.identity())
          .animate(CurvedAnimation(
              parent: animationController, curve: widget.resetCurve));
      animationController.forward(from: 0);
    }
  }

  Widget buildWidget(Widget zoomableWidget) {
    return InteractiveViewer(
      clipBehavior: widget.clipBehavior,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      transformationController: controller,
      onInteractionStart: (details) {
        if (fingersRequiredToPinch > 0 &&
            details.pointerCount != fingersRequiredToPinch) {
          return;
        }
        if (widget.useOverlay) {
          showOverlay(context);
        }
      },
      onInteractionEnd: (details) {
        if (overlayEntries.isEmpty) {
          return;
        }
        resetAnimation();
      },
      onInteractionUpdate: (details) {
        if (entry == null) {
          return;
        }
        scale = details.scale;
        entry?.markNeedsBuild();
      },
      panEnabled: false,
      boundaryMargin: widget.boundaryMargin,
      child: zoomableWidget,
    );
  }

  void showOverlay(BuildContext context) {
    final OverlayState overlay = Overlay.of(context);
    final RenderBox renderBox = context.findRenderObject()! as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    entry = OverlayEntry(builder: (context) {
      final double opacity = ((scale - 1) / (widget.maxScale - 1))
          .clamp(0, widget.maxOverlayOpacity);

      return Material(
        color: Colors.green.withValues(alpha: 0),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: opacity,
                child: Container(color: widget.overlayColor),
              ),
            ),
            Positioned(
              left: offset.dx,
              top: offset.dy,
              child: SizedBox(
                width: renderBox.size.width,
                height: renderBox.size.height,
                child: buildWidget(widget.child),
              ),
            ),
          ],
        ),
      );
    });
    overlay.insert(entry!);
    overlayEntries.add(entry!);
  }

  void removeOverlay() {
    for (final OverlayEntry entry in overlayEntries) {
      entry.remove();
    }
    overlayEntries.clear();
    entry = null;
  }
}
