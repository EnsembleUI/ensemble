import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'dart:async';

import 'package:ensemble_device_preview/ensemble_device_preview.dart';
import 'package:ensemble/deep_link_manager.dart';
import 'package:ensemble/ensemble.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/app_info.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/cdn_asset_cache.dart';
import 'package:ensemble/framework/config.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/definition_providers/provider.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/event/change_locale_events.dart';
import 'package:ensemble/framework/storage_manager.dart';
import 'package:ensemble/framework/theme/theme_loader.dart';
import 'package:ensemble/framework/theme_manager.dart';
import 'package:ensemble/framework/tv/apple_tv.dart';
import 'package:ensemble/framework/tv/apple_tv_back_bridge.dart';
import 'package:ensemble/framework/tv/apple_tv_scroll.dart';
import 'package:ensemble/framework/tv/apple_tv_size.dart';
import 'package:ensemble/framework/tv/tv_focus_provider.dart';
import 'package:ensemble/framework/widget/error_screen.dart';
import 'package:ensemble/framework/widget/screen.dart';
import 'package:ensemble/ios_deep_link_manager.dart';
import 'package:ensemble/layout/ensemble_page_route.dart';
import 'package:ensemble/navigation/navigation_models.dart';
import 'package:ensemble/page_model.dart';
import 'package:ensemble/util/upload_utils.dart';
import 'package:ensemble/util/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:workmanager/workmanager.dart';
import 'package:yaml/yaml.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

const String backgroundUploadTask = 'backgroundUploadTask';
const String backgroundBluetoothSubscribeTask =
    'backgroundBluetoothSubscribeTask';

const String ensembleMethodChannelName = 'com.ensembleui.host.platform';
GlobalKey<NavigatorState>? externalAppNavigateKey;
ScrollController? externalScrollController;

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case backgroundUploadTask:
        if (inputData == null) {
          throw LanguageError('Failed to parse data to upload');
        }
        try {
          final sendPort =
              IsolateNameServer.lookupPortByName(inputData['taskId']);
          final response = await UploadUtils.uploadFiles(
            fieldName: inputData['fieldName'] ?? 'file',
            files: (inputData['files'] as List)
                .map((e) => File.fromJson(json.decode(e)))
                .toList(),
            headers:
                Map<String, String>.from(json.decode(inputData['headers'])),
            method: inputData['method'],
            url: inputData['url'],
            fields: Map<String, String>.from(json.decode(inputData['fields'])),
            showNotification: inputData['showNotification'],
            progressCallback: (progress) {
              if (sendPort == null) return;
              sendPort.send({
                'progress': progress,
                'taskId': inputData['taskId'],
              });
            },
            onError: (error) {
              if (sendPort == null) return;
              sendPort.send(
                  {'error': error.toString(), 'taskId': inputData['taskId']});
            },
            taskId: inputData['taskId'],
          );

          if (sendPort == null || response == null) return response == null;

          sendPort.send({
            'responseBody': response.body,
            'taskId': inputData['taskId'],
            'responseHeaders': response.headers,
          });
        } catch (e) {
          throw LanguageError('Failed to process background upload task');
        }
        break;
      default:
        throw LanguageError('Unknown background task: $task');
    }
    return Future.value(true);
  });
}

/// use this as the root widget for Ensemble
class EnsembleApp extends StatefulWidget {
  EnsembleApp({
    super.key,
    this.screenPayload,
    this.ensembleConfig,
    this.externalMethods,
    this.externalWidgets,
    this.isPreview = false,
    this.placeholderBackgroundColor,
    this.onAppLoad,
    this.forcedLocale,
    this.child,
    this.tvFocusProvider,
    GlobalKey<NavigatorState>? navigatorKey,
    ScrollController? screenScroller,
  }) {
    externalAppNavigateKey = navigatorKey;
    externalScrollController = screenScroller;
  }

  static GlobalKey<NavigatorState>? get navigatorKey => externalAppNavigateKey;

  final ScreenPayload? screenPayload;
  final EnsembleConfig? ensembleConfig;
  final bool isPreview;
  final Map<String, Function>? externalMethods;

  // use this to pass in custom widgets that are not part of the Ensemble
  // framework. The key is the name of the widget and the value is a
  // function that returns a widget.
  final Map<String, CustomBuilder>? externalWidgets;

  // use this if you want to pass in a child widget instead of a screen
  final Widget? child;

  // for integration with external Flutter code
  final Function? onAppLoad;

  /// use this as the placeholder background while Ensemble is loading
  final Color? placeholderBackgroundColor;

  /// use this if you want the App to start out with this local
  final Locale? forcedLocale;

  /// Optional TV focus provider from host app.
  /// When provided, Ensemble widgets will use the host app's focus system
  /// instead of Ensemble's built-in TVFocusWidget. This enables seamless
  /// D-pad navigation between host app and Ensemble content.
  final TVFocusProvider? tvFocusProvider;

  @override
  State<StatefulWidget> createState() => EnsembleAppState();
}

class EnsembleAppState extends State<EnsembleApp> with WidgetsBindingObserver {
  bool notifiedAppLoad = false;
  late Future<EnsembleConfig> config;

  // user can force the locale at runtime using this.
  // Essentially this order: runtimeLocale ?? widget.forcedLocale ?? <system-detected locale>
  Locale? runtimeLocale;

  // our MaterialApp uses this key, so update this if we want to force
  // the entire App to reload (e.g. change Locale at runtime)
  Key? appKey;

  bool _hasInternet = true;
  late final StreamSubscription<List<ConnectivityResult>>
      _connectivitySubscription;
  StreamSubscription<ThemeChangeEvent>? _themeChangeSubscription;
  StreamSubscription<SetLocaleEvent>? _setLocaleSubscription;
  StreamSubscription<ClearLocaleEvent>? _clearLocaleSubscription;
  SemanticsHandle? _testSemanticsHandle;

  @override
  void initState() {
    super.initState();
    // Before our MaterialApp exists, so Menu reaches goBack handlers before
    // our Navigator (see AppleTVBackBridge). No-op outside Apple TV, or when
    // the host app already installed it.
    AppleTVBackBridge.install();
    WidgetsBinding.instance.addObserver(this);
    config = initApp();

    // Initialize connectivity listener.
    _updateConnectivity();
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen((_) => _updateConnectivity());

    // Initialize native features.
    if (!kIsWeb) {
      // Workmanager has no Apple TV implementation, and its only use
      // (background file upload) doesn't apply to a TV.
      if (!isAppleTV) {
        Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
      }
      initDeepLink(AppLifecycleState.resumed);
    }
    _themeChangeSubscription =
        AppEventBus().eventBus.on<ThemeChangeEvent>().listen((event) {
      if (!mounted) {
        return;
      }
      setState(() {});
    });

    // selecting a Locale at run time
    _setLocaleSubscription =
        AppEventBus().eventBus.on<SetLocaleEvent>().listen((event) {
      if (!mounted) {
        return;
      }
      if (runtimeLocale != event.locale) {
        runtimeLocale = event.locale;
        rebuildApp();
      }
    });
    _clearLocaleSubscription =
        AppEventBus().eventBus.on<ClearLocaleEvent>().listen((event) {
      if (!mounted) {
        return;
      }
      if (runtimeLocale != null) {
        runtimeLocale = null;
        rebuildApp();
      }
    });
    if (EnvConfig().isTestMode) {
      _testSemanticsHandle = SemanticsBinding.instance.ensureSemantics();
    }
  }

  /// Check the device’s connectivity and update the state.
  Future<void> _updateConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    if (!mounted) {
      return;
    }
    final hasInternetNow = result.any((r) => r != ConnectivityResult.none);

    // If connectivity has been restored, reinitialize the app
    if (!_hasInternet && hasInternetNow) {
      setState(() {
        config = initApp();
      });
    }

    if (_hasInternet != hasInternetNow) {
      setState(() {
        _hasInternet = hasInternetNow;
      });
    }

    // Update global connectivity state and always notify listeners so
    // late subscribers can still read the latest status.
    ConnectivityState().isOnline = hasInternetNow;
    AppEventBus()
        .eventBus
        .fire(ConnectivityChangeEvent(isOnline: hasInternetNow));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    Ensemble().notifyAppLifecycleStateChanged(state);
    initDeepLink(state);
  }

  void initDeepLink(AppLifecycleState state) {
    if (!kIsWeb) {
      if (Platform.isIOS) {
        IOSDeepLinkManager().init();
      } else {
        DeepLinkManager().init();
      }
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    _themeChangeSubscription?.cancel();
    _setLocaleSubscription?.cancel();
    _clearLocaleSubscription?.cancel();
    _testSemanticsHandle?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// initialize our App with the the passed in config or
  /// read from our ensemble-config file.
  Future<EnsembleConfig> initApp() async {
    await Ensemble().initManagers();
    StorageManager().setIsPreview(widget.isPreview);

    if (widget.externalMethods != null) {
      Ensemble().setExternalMethods(widget.externalMethods!);
    }

    if (widget.externalWidgets != null) {
      Ensemble().setExternalWidgets(widget.externalWidgets!);
    }

    // use the config if passed in
    if (widget.ensembleConfig != null) {
      // set the Ensemble config
      Ensemble().setEnsembleConfig(widget.ensembleConfig!);

      // if appBundle is not passed in, fetch it now
      if (widget.ensembleConfig!.appBundle == null) {
        return widget.ensembleConfig!.updateAppBundle();
      }
      await Ensemble.initializeAPIProviders(widget.ensembleConfig!);
      return Future<EnsembleConfig>.value(widget.ensembleConfig);
    }
    // else init from config file
    else {
      return Ensemble().initialize();
    }
  }

  /**
   * Completely rebuild our widget tree by changing the key.
   * This is often unnecessary unless for something like changing Locale
   * at runtime where a complete rebuild is needed.
   */
  void rebuildApp() {
    if (!mounted) {
      return;
    }
    setState(() {
      appKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: config,
        builder: ((context, snapshot) {
          if (snapshot.hasError) {
            return _appPlaceholderWrapper(
                placeholderWidget: ErrorScreen(LanguageError(
                    "Error loading configuration",
                    detailedError: snapshot.error.toString())));
          }

          // at this point we don't yet have the theme. It's best to have
          // a blank screen to prevent any background color changing while
          // the app is loading
          if (!snapshot.hasData) {
            // blank loading screen
            return _appPlaceholderWrapper(
                placeholderBackgroundColor: widget.placeholderBackgroundColor);
          }

          return renderApp(snapshot.data as EnsembleConfig);
        }));
  }

  void configureThemes(YamlMap doc, AppConfig config) {
    if (EnsembleThemeManager().initialized) {
      return;
    }
    Map<String, YamlMap> themes = {};
    String? defaultTheme;
    String? savedTheme = config.getSavedTheme();
    bool foundSelectedTheme = false;
    if (doc["Themes"] != null) {
      for (var theme in doc['Themes']) {
        String? themeName;
        if (theme is YamlMap) {
          themeName = theme.keys.first;
          YamlMap? themeMap = theme[themeName];
          if (themeMap != null) {
            if (themeMap.containsKey('default') &&
                themeMap['default'] == true) {
              defaultTheme = themeName;
            }
          }
        } else {
          themeName = theme;
        }
        themes[themeName!] = doc[themeName] ?? YamlMap();
        if (savedTheme != null &&
            themeName == savedTheme &&
            !foundSelectedTheme) {
          foundSelectedTheme = true;
        }
      }
    }
    if (themes.isNotEmpty && defaultTheme == null) {
      defaultTheme = themes.keys.first;
    }
    defaultTheme ??= EnsembleThemeManager.defaultThemeWhenNoneSpecified;
    if (themes.isEmpty) {
      //no themes defined, we'll assume eveyrthing is in the root
      themes[defaultTheme] = doc;
    }
    if (foundSelectedTheme && savedTheme != null) {
      defaultTheme = savedTheme;
    }
    EnsembleThemeManager()
        .init(context, themes, defaultTheme, localeThemes: doc["LocaleThemes"]);
  }

  Locale? resolveLocale(Locale? systemLocale,
      {DefinitionProvider? definitionProvider}) {
    // run sanity check on locale passed in from the outside
    Locale? maybeLocale = runtimeLocale ??
        widget.forcedLocale ??
        definitionProvider?.initialForcedLocale;
    if (maybeLocale != null &&
        kMaterialSupportedLanguages.contains(maybeLocale.languageCode)) {
      // the country code can still be invalid. How do we check validity?
      return maybeLocale;
    }
    return systemLocale;
  }

  Widget renderApp(EnsembleConfig config) {
    //even of there is no theme passed in, we still call init as thememanager would initialize with default styles
    if (config.appBundle?.theme?['cssStyling'] != false) {
      YamlMap? doc = config.appBundle?.theme;
      if (doc != null) {
        configureThemes(doc, AppConfig(context, AppInfo().appId));
      }
    }
    EnsembleThemeManager().setCurrentLocale(Ensemble().locale?.languageCode,
        notifyListeners: false);
    // notify external app once of EnsembleApp loading status
    if (widget.onAppLoad != null && !notifiedAppLoad) {
      widget.onAppLoad!.call();
      notifiedAppLoad = true;
    }

    // Determine the content based on whether a child was provided
    Widget content;
    if (widget.child != null) {
      // Use the provided child directly
      content = widget.child!;
    } else {
      // Create a Screen widget
      content = Screen(
        appProvider: AppProvider(definitionProvider: config.definitionProvider),
        screenPayload: widget.screenPayload,
        apiProviders: APIProviders.clone(config.apiProviders ?? {}),
        placeholderBackgroundColor: widget.placeholderBackgroundColor,
      );

      // Wrap the Screen in a Scaffold when not using child mode
      content = Scaffold(
          // This outer scaffold is where the background image would be (if specified)
          // We do not want it to resize on keyboard popping up
          // The Page's Scaffold can handle the resizing
          resizeToAvoidBottomInset: false,
          body: content);
    }

    ThemeData? theme;
    //if we have defined legacy themes at the root level or if thre is no Styles at the root level, we use the app level theme
    if (config.hasLegacyCustomAppTheme() ||
        EnsembleThemeManager().currentTheme()?.appThemeData == null) {
      //backward compatibility in case apps are using the old style of App level theming that is at the root level
      theme = config.getAppTheme();

      // Preserve tvFocusTheme from EnsembleThemeManager if available
      // This ensures TV focus styling works even with legacy themes
      final currentThemeData = EnsembleThemeManager().currentTheme()?.appThemeData;
      final tvFocusTheme = currentThemeData?.extension<EnsembleThemeExtension>()?.tvFocusTheme;
      if (tvFocusTheme != null) {
        final existingExtension = theme.extension<EnsembleThemeExtension>();
        if (existingExtension != null) {
          theme = theme.copyWith(
            extensions: [existingExtension.copyWith(tvFocusTheme: tvFocusTheme)],
          );
        }
      }
    } else {
      theme = EnsembleThemeManager().currentTheme()!.appThemeData;
    }

    StorageManager().setIsPreview(widget.isPreview);
    // The root route must carry the same typed metadata as subsequently pushed
    // Ensemble routes so reconciliation can treat it as canonical history.
    final rootDescriptor = widget.child == null
        ? EnsembleRouteDescriptor(
            screenId: widget.screenPayload?.screenId,
            screenName: widget.screenPayload?.screenName ??
                config.definitionProvider.getHomeScreenName(),
            inputs: widget.screenPayload?.arguments,
            isExternal: widget.screenPayload?.isExternal ?? false,
          )
        : null;
    final rootPayload = rootDescriptor?.toPayload();
    Widget app = MaterialApp(
      key: appKey,
      navigatorObservers: Ensemble().routeObservers,
      debugShowCheckedModeBanner: false,
      navigatorKey: Utils.globalAppKey,
      onNavigationNotification: _embeddedNavigationNotification,
      theme: theme,
      scrollBehavior: appleTVScrollBehavior,
      localizationsDelegates: getLocalizationDelegates(config),
      // Note that we either need supportedLocales or this callback.
      // Also note that the placeholder's MaterialApp also has the same
      // requirement even if it is just a placeholder.
      localeResolutionCallback: (systemLocale, _) {
        Ensemble().locale = resolveLocale(systemLocale,
            definitionProvider: config.definitionProvider);
        return Ensemble().locale;
      },
      home: widget.child != null ? content : null,
      onGenerateInitialRoutes: widget.child == null
          ? (_) => <Route<dynamic>>[
                EnsemblePageRouteNoTransitionBuilder(
                  screenWidget: content,
                  settings: EnsembleRouteSettings(
                    descriptor: rootDescriptor!,
                    payload: rootPayload!,
                  ),
                ),
              ]
          : null,
      // WidgetsApp's constructor assertion does not consider
      // onGenerateInitialRoutes a route provider. Keep this callback non-null
      // when `home` is null; the typed root route above remains authoritative.
      onGenerateRoute: widget.child == null ? (_) => null : null,
      useInheritedMediaQuery: widget.isPreview,
      builder: (context, child) {
        final appChild = widget.isPreview
            ? DevicePreview.appBuilder(context, child)
            : (child ?? SizedBox.shrink());
        final bundled = DefaultAssetBundle(
          bundle: EnsembleAssetBundle(parent: DefaultAssetBundle.of(context)),
          child: appChild,
        );
        // Wrapping the navigator here also scales dialogs and pushed screens.
        return isAppleTV &&
                appleTVAndroidTVSizeEnabled(config.envOverrides,
                    config.definitionProvider.getAppConfig()?.envVariables)
            ? AppleTVAndroidTVSize(child: bundled)
            : bundled;
      },
    );

    // adjust for text scaling globally
    var textScale =
        theme!.extension<EnsembleThemeExtension>()?.appTheme?.textScale;
    if (textScale != null) {
      if (textScale.enabled == false) {
        app = MediaQuery.withNoTextScaling(child: app);
      } else if (textScale.minFactor != null || textScale.maxFactor != null) {
        app = MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale.minFactor ?? 0.0,
            maxScaleFactor: textScale.maxFactor ?? double.infinity,
            child: app);
      }
    }

    if (EnsembleThemeManager().currentTheme() != null) {
      app = ThemeProvider(
          theme: EnsembleThemeManager().currentTheme()!, child: app);
    }
    // if ( config.apiProviders != null ) {
    //   app = APIProviders(
    //     providers: config.apiProviders!,
    //     child: app,
    //   );
    // }

    // Wrap with TV focus provider if provided by host app
    // This enables host app's focus system to manage Ensemble widgets
    if (widget.tvFocusProvider != null) {
      app = TVFocusProviderScope(
        provider: widget.tvFocusProvider!,
        child: app,
      );
    }

    return app;
  }

  // get the list of localization delegates
  List<LocalizationsDelegate> getLocalizationDelegates(EnsembleConfig config) {
    var localizationDelegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate
    ];
    // add translation delegate and country name delegate
    var translationDelegate = config.getI18NDelegate(
        forcedLocale: runtimeLocale ?? widget.forcedLocale);
    if (translationDelegate != null) {
      // we support showing all language names in the native locale (English in English locale, Inglés in Spanish locale)
      // but this means a size-able number of files to load i.e. (# of languages) x (all possible locales).
      // To turn this off add --dart-define=useLocalizedLanguageNames=false
      final bool useLocalizedLanguageNames = const bool.fromEnvironment(
          'useLocalizedLanguageNames',
          defaultValue: true);
      if (useLocalizedLanguageNames) {
        localizationDelegates.insert(0, LocaleNamesLocalizationsDelegate());
      }

      // add translation delegate
      localizationDelegates.insert(0, translationDelegate);
    }
    return localizationDelegates;
  }

  /// Embedded in a host app (a host Navigator above us): never report "can't
  /// handle Back", or this app's single-route navigator overrides the host and
  /// Android finishes the activity before the host's PopScope can run.
  /// "Can handle" still bubbles to the host, as without this override.
  NotificationListenerCallback<NavigationNotification>?
      get _embeddedNavigationNotification => Navigator.maybeOf(context) != null
          ? (notification) => !notification.canHandlePop
          : null;

  /// we are at the root here. Error/Spinner widgets need
  /// to be wrapped inside MaterialApp
  Widget _appPlaceholderWrapper(
      {Widget? placeholderWidget, Color? placeholderBackgroundColor}) {
    return MaterialApp(
        scrollBehavior: appleTVScrollBehavior,
        onNavigationNotification: _embeddedNavigationNotification,
        // even when this is the placeholder and will be replaced later, we still
        // need to either set supportedLocales or handle localeResolutionCallback.
        // Without this the system locale will be incorrect the first time.
        //
        // Also note we pass in the definitionProvider. This is only needed when
        // the EnsembleConfig is passed in directly (without fetching it) and
        // might contain the forcedLocale. For some reason localeResolutionCallback()
        // will only be called once here and not again when the actual App is loaded.
        // An example is when running integration test with another locale.
        localeResolutionCallback: (systemLocale, _) {
          Ensemble().locale = resolveLocale(systemLocale,
              definitionProvider: widget.ensembleConfig?.definitionProvider);
          return Ensemble().locale;
        },
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate
        ],
        home: Scaffold(
            backgroundColor: placeholderBackgroundColor,
            body: placeholderWidget));
  }
}
