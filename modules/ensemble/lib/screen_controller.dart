// ignore_for_file: use_build_context_synchronously, avoid_print

import 'dart:async';

import 'package:ensemble/action/action_execution_interceptor.dart';
import 'package:ensemble/action/face_camera_actions.dart';
import 'package:ensemble/action/invoke_api_action.dart';
import 'package:ensemble/action/navigation_action.dart';
import 'package:ensemble/action/upload_files_action.dart';
import 'package:ensemble/ensemble.dart';
import 'package:ensemble/ensemble_app.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/bindings.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/devmode.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/stub/camera_manager.dart';
import 'package:ensemble/framework/stub/face_camera_manager.dart';
import 'package:ensemble/framework/theme/theme_loader.dart';
import 'package:ensemble/framework/theme_manager.dart';
import 'package:ensemble/framework/tv/apple_tv_scroll.dart';
import 'package:ensemble/framework/tv/tv_focus_provider.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble/framework/view/page.dart' as ensemble;
import 'package:ensemble/framework/view/page_group.dart';
import 'package:ensemble/framework/widget/modal_screen.dart';
import 'package:ensemble/framework/widget/screen.dart';
import 'package:ensemble/framework/widget/toast.dart';
import 'package:ensemble/layout/ensemble_page_route.dart';
import 'package:ensemble/navigation/ensemble_navigation_manager.dart';
import 'package:ensemble/navigation/ensemble_route_factory.dart';
import 'package:ensemble/navigation/navigation_models.dart';
import 'package:ensemble/page_model.dart';
import 'package:ensemble/util/ensemble_utils.dart';
import 'package:ensemble/util/notification_utils.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble/widget/stub_widgets.dart';
import 'package:ensemble_ts_interpreter/errors.dart';
import 'package:ensemble_ts_interpreter/invokables/invokablepromises.dart';
import 'package:ensemble_ts_interpreter/parser/newjs_interpreter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ensemble_walletconnect/ensemble_walletconnect.dart';
import 'package:web_socket_client/web_socket_client.dart';
import 'package:yaml/yaml.dart';

import 'framework/widget/wallet_connect_modal.dart';

/// Singleton that holds the page model definition
/// and operations for the current screen
class ScreenController {
  // Singleton
  static final ScreenController _instance = ScreenController._internal();
  static const Object _executionScopeZoneKey = #ensembleExecutionScope;

  /// Keep track of the most recent screen context so global listeners
  /// (e.g. connectivity) can execute actions against the active screen.
  BuildContext? _currentScreenContext;

  ScreenController._internal();

  factory ScreenController() {
    return _instance;
  }

  /// Register the BuildContext for the currently visible Screen.
  void registerCurrentScreenContext(BuildContext context) {
    _currentScreenContext = context;
  }

  /// Get the most recently registered Screen context, if any.
  BuildContext? get currentScreenContext => _currentScreenContext;

  /// get the ScopeManager given the context
  ScopeManager? getScopeManager(BuildContext context) {
    final executionScope = ActionExecutionInterceptor.current?.currentScope;
    if (executionScope != null) return executionScope;

    // get the current scope of the widget that invoked this. It gives us
    // the data context to evaluate expression
    ScopeManager? scopeManager = DataScopeWidget.getScope(context);

    // when context is at the root View, we can't reach the DataScopeWidget which is
    // actually a child of View. Let's just get the scopeManager directly.
    // TODO: find a better more consistent way of getting ScopeManager
    if (scopeManager == null && context.widget is ensemble.Page) {
      scopeManager = (context.widget as ensemble.Page).rootScopeManager;
    }

    // If we still can't find a ScopeManager, look into the PageGroupWidget
    // which extends the DataScopeWidget. We have to do this again since
    // Unfortunately look up only works by exact type (and not inherited type)
    scopeManager ??= PageGroupWidget.getScope(context);

    return scopeManager;
  }

  bool _validateFormat(String? value) {
    if (value == null) {
      return false;
    }
    List<String> parts = value.split(".");
    return parts.length == 2 && parts[0].isNotEmpty && parts[1].isNotEmpty;
  }

  dynamic runGlobalScriptHandler(String key, String inputs) {
    dynamic payload;
    final env =
        Ensemble().getConfig()?.definitionProvider.getAppConfig()?.envVariables;

    if (env != null && env.containsKey(key)) {
      final value = env[key];
      if (!_validateFormat(value)) {
        print('Please specify $key properly in script.function syntax');
        return;
      }
      final data = env[key]!.split('.');

      final library = data[0];
      final function = data[1];
      final codeBlock = "$function($inputs)";
      payload = executeGlobalFunction(
          Utils.globalAppKey.currentContext!, library, codeBlock);
      return payload;
    } else {
      print("$key not found in environment variables");
    }
    return null;
  }

  dynamic executeGlobalFunction(
      BuildContext buildContext, String libraryName, String codeBlock) {
    final parsedCode = Ensemble().getConfig()?.getGlobalfunction(libraryName);
    if (parsedCode == null) {
      print('GlobalScript: Failed to find $libraryName.$codeBlock');
      return;
    }
    DataContext context =
        DataContext(buildContext: buildContext, initialMap: {});

    JSInterpreter(parsedCode.code, parsedCode.program, context).evaluate();
    var p = JSInterpreter.parseCode(codeBlock);

    return JSInterpreter(codeBlock, p, context).evaluate();
  }

  /// The scope an action started from [context] should run in: the scope of the
  /// action currently executing (zone), otherwise the nearest widget scope.
  ScopeManager _resolveScopeManager(BuildContext context) {
    final scopedExecution = Zone.current[_executionScopeZoneKey];
    final ScopeManager? scopeManager = scopedExecution is ScopeManager
        ? scopedExecution
        : getScopeManager(context);
    if (scopeManager == null) {
      throw Exception('Cannot find ScopeManager to execute action');
    }
    return scopeManager;
  }

  /// handle Action e.g invokeAPI
  Future<void> executeAction(BuildContext context, EnsembleAction action,
      {EnsembleEvent? event}) {
    return executeActionWithScope(
        context, _resolveScopeManager(context), action,
        event: event);
  }

  /// Runs an invokeAPI action in the same scope as [executeAction] would, but
  /// returns the API response so JavaScript callers can await it. The API's
  /// own onResponse/onError handlers still run as usual.
  ///
  /// This is deliberately separate from [executeAction]: the general action
  /// path discards each action's result, and `executeInOrder` groups rely on
  /// that, so returning results there would change existing YAML sequencing.
  Future<Response> invokeAPIAndWait(
      BuildContext context, InvokeAPIAction action) {
    final scopeManager = _resolveScopeManager(context);
    // same stale-context recovery as nowExecuteAction
    if (!context.mounted) {
      context = scopeManager.dataContext.buildContext;
    }
    return runZoned(() async {
      Response? response;
      Future<void> proceed() async {
        response = await action.execute(context, scopeManager) as Response;
      }

      final interceptor = ActionExecutionInterceptor.current;
      if (interceptor == null) {
        await proceed();
      } else {
        await interceptor.dispatch(context, scopeManager, action, proceed);
      }
      if (response == null) {
        throw StateError(
            'API action ${action.apiName} did not return a response');
      }
      return response!;
    }, zoneValues: {_executionScopeZoneKey: scopeManager});
  }

  Future<void> executeActionWithScope(
      BuildContext context, ScopeManager scopeManager, EnsembleAction action,
      {EnsembleEvent? event}) {
    return runZoned(
      () => nowExecuteAction(context, action, scopeManager, event: event),
      zoneValues: {_executionScopeZoneKey: scopeManager},
    );
  }

  /// internally execute an Action
  Future<void> nowExecuteAction(BuildContext context, EnsembleAction action,
      ScopeManager providedScopeManager,
      {EnsembleEvent? event}) async {
    // Resolve APIs from the executing scope so action/widget overlays remain
    // available to asynchronous callbacks after the initial dispatch returns.
    final scopedApiMap = providedScopeManager.resolveApiMap();

    // create a new ephemeral scope to append common data.
    // ScopeManager scopeManager =
    //     providedScopeManager.createChildScope(ephemeral: true);
    // if (action.initiator != null) {
    //   scopeManager.dataContext.addInvokableContext('this', action.initiator!);
    // }
    // if (event != null) {
    //   scopeManager.dataContext.addInvokableContext('event', event);
    // }

    // temporary until a proper fix. Overwrite the original scope itself
    // since action requires the original scope to update the data.
    // The below will cause "this" and "event" to permanently attach to the
    // context
    ScopeManager scopeManager = providedScopeManager;
    if (action.initiator != null) {
      scopeManager.dataContext.addInvokableContext('this', action.initiator!);
    }
    if (event != null) {
      scopeManager.dataContext.addInvokableContext('event', event);
    }

    /// widget's buildContext can be stale if the widget is rebuilt by the parent,
    /// in which case we fallback to parent ScopeManager's buildContext.
    /// Note that this is not guaranteed to be active either but often time
    /// it is enough to recover from stale Context
    if (!context.mounted) {
      context = scopeManager.dataContext.buildContext;
    }

    final interceptor = ActionExecutionInterceptor.current;
    if (interceptor != null) {
      return runZoned(
        () => interceptor.dispatch(
            context,
            scopeManager,
            action,
            () => _execute(context, action, scopedApiMap, scopeManager,
                isolated: true)),
        zoneValues: {_executionScopeZoneKey: scopeManager},
      );
    }
    return _execute(context, action, scopedApiMap, scopeManager);
  }

  Future<void> _execute(BuildContext context, EnsembleAction action,
      Map<String, YamlMap>? apiMap, ScopeManager scopeManager,
      {bool isolated = false}) async {
    // Automatically configure and resolve styles for actions that use HasStyles
    EnsembleThemeManager().applyActionStyles(context, scopeManager, action);

    /// TODO: The below Actions should be move to their execute() functions
    if (action is NavigateExternalScreen) {
      return action.execute(context, scopeManager);
    } else if (action is BaseNavigateScreenAction) {
      // process input parameters
      Map<String, dynamic>? nextArgs = {};
      action.payload?.forEach((key, value) {
        nextArgs[key] = scopeManager.dataContext.eval(value);
      });

      RouteOption? routeOption;
      // A null stack preserves legacy Navigator behavior. An explicit empty
      // stack is meaningful and makes the destination the new root.
      final usesCustomStack =
          action is NavigateScreenAction && action.stack != null;
      List<EnsembleRouteDescriptor>? desiredHistory;
      EnsembleRouteDescriptor? destinationDescriptor;
      if (action is NavigateScreenAction) {
        if (action.options?['clearAllScreens'] == true) {
          routeOption = RouteOption.clearAllScreens;
        } else if (action.options?['replaceCurrentScreen'] == true) {
          routeOption = RouteOption.replaceCurrentScreen;
        }
        if (usesCustomStack) {
          if (routeOption != null) {
            throw LanguageError(
                'navigateScreen.stack cannot be combined with options.clearAllScreens or options.replaceCurrentScreen.');
          }
          if (action.asExternal) {
            throw LanguageError(
                'navigateScreen.stack cannot be used with asExternal.');
          }
          final destinationName = _requiredEvaluatedScreenName(
            action.screenName,
            scopeManager,
            'navigateScreen.name',
          );
          desiredHistory = <EnsembleRouteDescriptor>[];
          for (var index = 0; index < action.stack!.length; index++) {
            final entry = action.stack![index];
            final screenName = _requiredEvaluatedScreenName(
              entry.name,
              scopeManager,
              'navigateScreen.stack[$index].name',
            );
            desiredHistory.add(EnsembleRouteDescriptor(
              screenName: screenName,
              inputs: _evaluateNavigationInputs(entry.inputs, scopeManager),
            ));
          }
          destinationDescriptor = EnsembleRouteDescriptor(
            screenName: destinationName,
            inputs: nextArgs,
            isExternal: action.isExternal,
          );
          await _validateNavigationDescriptors(
            desiredHistory,
            destinationDescriptor,
          );
        }
      }

      // dismiss all toasts, dialog, and bottom sheet by default
      if ((action.options?['dismissToasts'] ??
              action.options?['closeToasts']) !=
          false) {
        ToastController().closeToast();
      }
      if (action.options?['dismissDialog'] != false) {
        await EnsembleUtils.dismissDialog(null, context);
      }
      if (action.options?['dismissBottomSheet'] != false) {
        await EnsembleUtils.dismissBottomSheet(null, context);
      }

      /// TODO: if the initiator widget has been re-build or removed
      /// (e.g visible=false), the context is no longer valid. See if
      /// all Actions need the context or just navigateScreen and refactor
      if (!context.mounted) {
        context = scopeManager.dataContext.buildContext;
      }

      PageRouteBuilder routeBuilder;
      if (usesCustomStack) {
        final navigator = Utils.globalAppKey.currentState;
        if (navigator == null) {
          throw RuntimeError(
              'navigateScreen.stack could not find the Ensemble navigator.');
        }
        routeBuilder =
            await EnsembleNavigationManager.instance.navigateWithHistory(
          navigator: navigator,
          history: desiredHistory!,
          destination: destinationDescriptor!,
          createRoute: (descriptor, {required animate}) => createEnsembleRoute(
            navigator.context,
            descriptor,
            transition: action.transition,
            animate: animate,
          ),
        );
      } else {
        routeBuilder = await navigateToScreen(
          context,
          screenName: scopeManager.dataContext.eval(action.screenName),
          asModal: action.asModal,
          routeOption: routeOption,
          pageArgs: nextArgs,
          transition: action.transition,
          isExternal: action.isExternal,
          asExternal: action.asExternal,
        );
      }

      if (action is NavigateScreenAction && action.onNavigateBack != null) {
        routeBuilder.popped.then((data) {
          if (EnsembleNavigationManager.instance.exitReasonFor(routeBuilder) !=
              EnsembleRouteExitReason.back) {
            return;
          }
          // animating transition while executing this Action causes stutter
          // if we do some heaviy processing. Delay it
          Future.delayed(
              const Duration(milliseconds: 300),
              () => executeActionWithScope(
                  context, scopeManager, action.onNavigateBack!,
                  event: EnsembleEvent(null, data: data)));
        });
      } else if (action is NavigateModalScreenAction &&
          action.onModalDismiss != null &&
          routeBuilder.fullscreenDialog) {
        // callback on modal pop
        routeBuilder.popped.whenComplete(() {
          executeActionWithScope(context, scopeManager, action.onModalDismiss!);
        });
      }
      if (usesCustomStack) {
        // Legacy navigateScreen completes when its pushed route is popped.
        // Keep that action timing separate from the manager's transaction
        // completion, which finishes after the destination push is accepted.
        await routeBuilder.popped;
      }
    } else if (action is ShowCameraAction) {
      GetIt.I<CameraManager>().openCamera(context, action, scopeManager);
    } else if (action is ShowFaceCameraAction) {
      GetIt.I<FaceCameraManager>().openFaceCamera(context, action, scopeManager);
    } else if (action is StartTimerAction) {
      // validate
      bool isRepeat = action.isRepeat(scopeManager.dataContext);
      int? repeatInterval = action.getRepeatInterval(scopeManager.dataContext);
      if (isRepeat && repeatInterval == null) {
        throw LanguageError(
            "${ActionType.startTimer.name}'s repeatInterval needs a value when repeat is on");
      }

      int delay = action.getStartAfter(scopeManager.dataContext) ??
          (isRepeat ? repeatInterval! : 0);

      // we always execute at least once, delayed by startAfter and fallback to repeatInterval (or immediate if startAfter is 0)
      final timer = Timer(Duration(seconds: delay), () {
        // execute the action
        executeActionWithScope(context, scopeManager, action.onTimer);

        // if no repeat, execute onTimerComplete
        if (!isRepeat) {
          if (action.onTimerComplete != null) {
            executeActionWithScope(
                context, scopeManager, action.onTimerComplete!);
          }
        }
        // else repeating timer
        else if (repeatInterval != null) {
          int? maxTimes = action.getMaxTimes(scopeManager.dataContext);

          /// repeatCount value of null means forever by default
          int? repeatCount = maxTimes != null ? maxTimes - 1 : null;
          if (repeatCount != 0) {
            int counter = 0;
            final periodicTimer =
                Timer.periodic(Duration(seconds: repeatInterval), (timer) {
              // execute the action
              executeActionWithScope(context, scopeManager, action.onTimer);

              // automatically cancel timer when repeatCount is reached
              if (repeatCount != null && ++counter == repeatCount) {
                timer.cancel();

                // timer terminates, call onTimerComplete
                if (action.onTimerComplete != null) {
                  executeActionWithScope(
                      context, scopeManager, action.onTimerComplete!);
                }
              }
            });

            // save our timer to our PageData since user may want to cancel at anytime
            // and also when we navigate away from the page
            scopeManager.addTimer(action, periodicTimer);
          }
        }
      });
      scopeManager.addTimer(action, timer);
    } else if (action is StopTimerAction) {
      try {
        scopeManager.removeTimer(action.id);
      } catch (e) {
        debugPrint(
            'error when trying to stop timer with name ${action.id}. Error: ${e.toString()}');
      }
    } else if (action is ExecuteCodeAction) {
      action.inputs?.forEach((key, value) {
        dynamic val = scopeManager.dataContext.eval(value);
        if (val != null) {
          scopeManager.dataContext.addDataContextById(key, val);
        }
      });
      // code execution relies on the correct Context for proper execution.
      // It looks up the context from ScopeManager which maybe incorrect.
      // Here we adjust the correct context
      DataContext newDataContext =
          scopeManager.dataContext.createChildContext(newBuildContext: context);
      final result =
          newDataContext.evalCode(action.codeBlock, action.codeBlockSpan);
      if (result is JSPromise) {
        try {
          await result.toFuture();
        } catch (error, stack) {
          final jsError =
              error is JSException ? error : JSException(0, error.toString());
          FlutterError.reportError(FlutterErrorDetails(
            exception: CodeError(jsError, action.codeBlockSpan.start),
            stack: stack,
            library: 'Javascript',
            context: ErrorSummary(
                'Javascript error when running code block - ${action.codeBlock}'),
          ));
        }
      }

      if (action.onComplete != null) {
        executeActionWithScope(context, scopeManager, action.onComplete!);
      }
    } else if (action is OpenUrlAction) {
      dynamic value = scopeManager.dataContext.eval(action.url);
      value ??= '';
      launchUrl(Uri.parse(value),
          mode: (action.openInExternalApp)
              ? LaunchMode.externalApplication
              : LaunchMode.platformDefault);
    } else if (action is FileUploadAction) {
      await uploadFiles(
          action: action,
          context: context,
          dataContext: scopeManager.dataContext,
          apiMap: apiMap,
          scopeManager: scopeManager);
    } else if (action is SignInAnonymousAction) {
      await GetIt.I<SignInAnonymous>().signInAnonymously(context, action: action);
    } else if (action is SignInWithCustomTokenAction) {
      await GetIt.I<SignInWithCustomToken>().signInWithCustomToken(context, action: action);
    } else if (action is WalletConnectAction) {
      //  TODO store session:  WalletConnectSession? session = await sessionStorage.getSession();

      BuildContext? dialogContext;

      final WalletConnect walletConnect = WalletConnect(
        bridge: 'https://bridge.walletconnect.org',
        clientMeta: PeerMeta(
          name: action.appName,
          description: action.appDescription,
          url: action.appUrl,
          icons:
              action.appIconUrl != null ? <String>[action.appIconUrl!] : null,
        ),
      );

      if (action.id != null) {
        scopeManager.dataContext
            .addDataContextById(action.id!, WalletData(walletConnect));
      }

      if (walletConnect.connected) {
        // TODO works when session is stored
        return;
      }

      walletConnect.on('connect', (SessionStatus? session) {
        if (dialogContext != null) {
          Navigator.pop(dialogContext!);
        }
        updateWalletData(action, scopeManager, context);
      });
      walletConnect.on('session_update', (Object? session) {
        if (dialogContext != null) {
          Navigator.pop(dialogContext!);
        }
        updateWalletData(action, scopeManager, context);
      });
      walletConnect.on('disconnect', (Object? session) {
        updateWalletData(action, scopeManager, context);
      });

      try {
        walletConnect.createSession(onDisplayUri: (String uri) async {
          if (kIsWeb) {
            showDialog(
              context: context,
              builder: (context) {
                dialogContext = context;
                return WalletConnectModal(qrData: uri);
              },
            );
            return;
          }
          launchUrlString(uri, mode: LaunchMode.externalApplication);
        });
      } on Exception catch (_) {
        if (action.onError != null) executeAction(context, action.onError!);
        throw LanguageError('Unable to create wallet connect session');
      }
    } else if (action is NotificationAction) {
      notificationUtils.context = context;
      notificationUtils.onRemoteNotification = action.onReceive;
      notificationUtils.onRemoteNotificationOpened = action.onTap;
    } else if (action is AuthorizeOAuthAction) {
      // TODO
    } else if (action is ConnectSocketAction) {
      dynamic resolveURI(String uri) {
        final result = scopeManager.dataContext.eval(uri);
        return Uri.tryParse(result);
      }

      for (var element in action.inputs?.entries ?? const Iterable.empty()) {
        dynamic value = scopeManager.dataContext.eval(element.value);
        scopeManager.dataContext.addDataContextById(element.key, value);
      }
      final socketName = action.name;
      final socketService = SocketService();
      final (WebSocket socket, EnsembleSocket data) =
          socketService.connect(socketName, resolveURI);
      final connectionStateSub = socket.connection.listen(
        (event) {
          if (event is Connected || event is Reconnected) {
            if (data.onSuccess != null) {
              ScreenController().executeAction(context, data.onSuccess!);
            }

            if (action.onSuccess != null) {
              ScreenController().executeAction(context, action.onSuccess!);
            }
            return;
          }
          if (event is Disconnected && data.onDisconnect != null) {
            ScreenController().executeAction(context, data.onDisconnect!);
            return;
          }
          if (event is Reconnecting && data.onReconnecting != null) {
            ScreenController().executeAction(context, data.onReconnecting!);
            return;
          }
        },
      );

      final subscription = socket.messages.listen((message) {
        if (data.onReceive == null) return;

        scopeManager.dataContext
            .addInvokableContext(socketName, EnsembleSocketInvokable(message));
        scopeManager.dispatch(
            ModelChangeEvent(SimpleBindingSource(socketName), message));
        ScreenController().executeAction(context, data.onReceive!);
      });
      socketService.setSubscription(socketName, subscription);
      socketService.setConnectionSubscription(socketName, connectionStateSub);
    } else if (action is DisconnectSocketAction) {
      final socketService = SocketService();
      await socketService.disconnect(action.name);
    } else if (action is MessageSocketAction) {
      final socketService = SocketService();
      final message = scopeManager.dataContext.eval(action.message);
      socketService.message(action.name, message);
    }
    // catch-all. All Actions should just be using this
    else {
      final execution = action.execute(context, scopeManager);
      if (isolated) await execution;
    }
  }

  void updateWalletData(WalletConnectAction action, ScopeManager? scopeManager,
      BuildContext context) {
    if (action.id != null && scopeManager != null) {
      final walletData = scopeManager.dataContext.getContextById(action.id!);
      scopeManager.dispatch(
          ModelChangeEvent(SimpleBindingSource(action.id!), walletData));
      if (action.onComplete != null) executeAction(context, action.onComplete!);
    }
  }

  /// executing a code block
  /// also scope the Initiator to *this* variable
  /*void executeCodeBlock(DataContext dataContext, Invokable initiator, String codeBlock) {
    // scope the initiator to *this* variable
    DataContext localizedContext = dataContext.clone();
    localizedContext.addInvokableContext('this', initiator);
    localizedContext.evalCode(codeBlock);
  }*/

  void dispatchStorageChanges(BuildContext context, String key, dynamic value) {
    ScopeManager? scopeManager = getScopeManager(context);
    if (scopeManager != null) {
      scopeManager.dispatch(ModelChangeEvent(StorageBindingSource(key), value));
    }

    // Also dispatch to PageGroup's ScopeManager if different
    ScopeManager? pageGroupScopeManager = PageGroupWidget.getScope(context);
    if (pageGroupScopeManager != null &&
        pageGroupScopeManager != scopeManager) {
      pageGroupScopeManager
          .dispatch(ModelChangeEvent(StorageBindingSource(key), value));
    }
  }

  void dispatchDeviceChanges(
      BuildContext context, String property, dynamic value) {
    ScopeManager? scopeManager = getScopeManager(context);

    if (scopeManager != null) {
      scopeManager
          .dispatch(ModelChangeEvent(DeviceBindingSource(property), value));
    }
  }

  void dispatchSystemStorageChanges(
      BuildContext context, String key, dynamic value,
      {required String storagePrefix}) {
    getScopeManager(context)?.dispatch(ModelChangeEvent(
        SystemStorageBindingSource(key, storagePrefix: storagePrefix), value));
  }

  String _requiredEvaluatedScreenName(
    dynamic rawName,
    ScopeManager scopeManager,
    String path,
  ) {
    final evaluated = scopeManager.dataContext.eval(rawName);
    final screenName = Utils.optionalString(evaluated)?.trim();
    if (screenName == null || screenName.isEmpty) {
      throw LanguageError('$path must resolve to a non-empty screen name.');
    }
    return screenName;
  }

  Map<String, dynamic>? _evaluateNavigationInputs(
    Map<String, dynamic>? inputs,
    ScopeManager scopeManager,
  ) {
    if (inputs == null) return null;
    return inputs.map((key, value) =>
        MapEntry(key, _evaluateNavigationValue(value, scopeManager)));
  }

  dynamic _evaluateNavigationValue(dynamic value, ScopeManager scopeManager) {
    if (value is Map) {
      return value.map((key, nestedValue) => MapEntry(
          key.toString(), _evaluateNavigationValue(nestedValue, scopeManager)));
    }
    if (value is List) {
      return value
          .map((entry) => _evaluateNavigationValue(entry, scopeManager))
          .toList(growable: false);
    }
    return scopeManager.dataContext.eval(value);
  }

  Future<void> _validateNavigationDescriptors(
    List<EnsembleRouteDescriptor> history,
    EnsembleRouteDescriptor destination,
  ) async {
    final definitionProvider = Ensemble().getConfig()?.definitionProvider;
    if (definitionProvider == null) {
      throw RuntimeError(
          'navigateScreen.stack cannot resolve screens before the app is initialized.');
    }

    Future<Object?> validate(EnsembleRouteDescriptor descriptor) async {
      try {
        await definitionProvider.getDefinition(
            screenName: descriptor.screenName);
        return null;
      } catch (error) {
        return error;
      }
    }

    // These lookups are independent. Running them together prevents the delay
    // of a large declarative history from growing by one network/cache round
    // trip per entry. Errors are inspected in declaration order below so the
    // public indexed diagnostics remain deterministic.
    final validations = await Future.wait<Object?>(<Future<Object?>>[
      ...history.map(validate),
      if (!destination.isExternal) validate(destination),
    ]);

    for (var index = 0; index < history.length; index++) {
      final error = validations[index];
      if (error != null) {
        throw LanguageError(
          'navigateScreen.stack[$index] references unknown screen "${history[index].screenName}".',
          detailedError: error.toString(),
        );
      }
    }

    if (destination.isExternal) {
      if (!Ensemble()
          .externalScreenWidgets
          .containsKey(destination.screenName)) {
        throw LanguageError(
            'navigateScreen references unknown external screen "${destination.screenName}".');
      }
      return;
    }
    final destinationError = validations.last;
    if (destinationError != null) {
      throw LanguageError(
        'navigateScreen references unknown screen "${destination.screenName}".',
        detailedError: destinationError.toString(),
      );
    }
  }

  PageRouteBuilder<dynamic> createEnsembleRoute(
    BuildContext context,
    EnsembleRouteDescriptor descriptor, {
    Map<String, dynamic>? transition,
    bool animate = true,
  }) {
    final factory = EnsembleRouteFactory((routeDescriptor) => getScreen(
          screenId: routeDescriptor.screenId,
          screenName: routeDescriptor.screenName,
          pageArgs: routeDescriptor.inputs,
          isExternal: routeDescriptor.isExternal,
        ));
    return factory.create(
      context,
      descriptor,
      transition: transition,
      animate: animate,
    );
  }

  /// Navigate to another
  /// [screenName] - navigate to the screen if specified, otherwise to appHome
  /// [asModal] - shows the App in a regular or modal screen
  /// [replace] - whether to replace the current route on the stack, such that
  /// navigating back will skip the current route.
  /// [pageArgs] - Key/Value pairs to send to the screen if it takes input parameters
  Future<PageRouteBuilder> navigateToScreen(
    BuildContext context, {
    String? screenId,
    String? screenName,
    bool? asModal,
    RouteOption? routeOption,
    Map<String, dynamic>? pageArgs,
    Map<String, dynamic>? transition,
    bool isExternal = false,
    bool asExternal = false,
  }) async {
    PageType pageType = asModal == true ? PageType.modal : PageType.regular;

    Widget screenWidget = getScreen(
      screenId: screenId,
      screenName: screenName,
      asModal: asModal,
      pageArgs: pageArgs,
      isExternal: isExternal,
    );

    // When navigating externally (asExternal: true), wrap screen with Theme
    // to ensure theme (including TV focus styling) continues to work on the external navigator.
    //
    // IMPORTANT: We intentionally do NOT wrap with TVFocusProviderScope here because:
    // - TVFocusProviderScope interferes with TabBar and TextInput focus handling
    // - For external pages, TV focus colors must come from Theme (via Tokens.TV in theme.yaml)
    // - The TVFocusProvider from host app only works on pages inside EnsembleApp's navigator
    if (asExternal) {
      // Get theme from EnsembleThemeManager
      final ensembleThemeData = EnsembleThemeManager().currentTheme()?.appThemeData;
      if (ensembleThemeData != null) {
        screenWidget = Theme(
          data: ensembleThemeData,
          child: screenWidget,
        );
      }
      // Same for scrolling: the host app's scroll behavior would apply.
      screenWidget = withAppleTVScrollBehavior(screenWidget);
    }

    Map<String, dynamic>? defaultTransitionOptions =
        Theme.of(context).extension<EnsembleThemeExtension>()?.transitions ??
            {};

    final _pageType = pageType == PageType.modal ? 'modal' : 'page';

    final transitionType = PageTransitionTypeX.fromString(
        transition?['type'] ?? defaultTransitionOptions[_pageType]?['type']);
    final alignment = Utils.getAlignment(transition?['alignment'] ??
        defaultTransitionOptions[_pageType]?['alignment']);
    final duration = Utils.getInt(
        transition?['duration'] ??
            defaultTransitionOptions[_pageType]?['duration'],
        fallback: 250);

    final descriptor = EnsembleRouteDescriptor(
      screenId: screenId,
      screenName: screenName,
      inputs: pageArgs,
      isExternal: isExternal,
      pageType: pageType,
    );
    final routeSettings = EnsembleRouteSettings(
      descriptor: descriptor,
      payload: descriptor.toPayload(pageType: pageType),
    );

    PageRouteBuilder route = getScreenBuilder(
      screenWidget,
      pageType: pageType,
      transitionType: transitionType,
      alignment: alignment,
      duration: duration,
      settings: routeSettings,
    );
    // push the new route and remove all existing screens. This is suitable for logging out.
    if (routeOption == RouteOption.clearAllScreens) {
      if (asExternal) {
        externalAppNavigateKey?.currentState
            ?.pushAndRemoveUntil(route, (route) => false);
      } else {
        EnsembleNavigationManager.instance
            .markAllRoutes(EnsembleRouteExitReason.rootCleared);
        await Navigator.pushAndRemoveUntil(context, route, (route) => false);
      }
    } else if (routeOption == RouteOption.replaceCurrentScreen) {
      if (asExternal) {
        externalAppNavigateKey?.currentState?.pushReplacement(route);
      } else {
        EnsembleNavigationManager.instance
            .markCurrentRoute(EnsembleRouteExitReason.replaced);
        await Navigator.pushReplacement(context, route);
      }
    } else {
      if (asExternal) {
        externalAppNavigateKey?.currentState?.push(route);
      } else {
        await Navigator.push(context, route);
      }
    }
    return route;
  }

  /// get the screen widget. If screen is not specified, return the home screen
  Widget getScreen({
    Key? key,
    String? screenId,
    String? screenName,
    bool? asModal,
    Map<String, dynamic>? pageArgs,
    required bool isExternal,
  }) {
    DevMode.screenId = screenId;
    DevMode.screenName = screenName;
    PageType pageType = asModal == true ? PageType.modal : PageType.regular;
    Key widgetKey = key ?? ValueKey(screenId ?? screenName ?? 'default');
    return Screen(
        key: widgetKey,
        appProvider: AppProvider(
            definitionProvider: Ensemble().getConfig()!.definitionProvider),
        screenPayload: ScreenPayload(
          screenId: screenId,
          screenName: screenName,
          pageType: pageType,
          arguments: pageArgs,
          isExternal: isExternal,
        ),
        apiProviders:
            APIProviders.clone(Ensemble().getConfig()!.apiProviders ?? {}));
  }

  /// return a wrapper for the screen widget
  /// with custom animation for different pageType
  PageRouteBuilder getScreenBuilder(
    Widget screenWidget, {
    PageType? pageType,
    PageTransitionType? transitionType,
    Alignment? alignment,
    int? duration,
    RouteSettings? settings,
  }) {
    const enableTransition =
        bool.fromEnvironment('transitions', defaultValue: true);

    if (!enableTransition) {
      return EnsemblePageRouteNoTransitionBuilder(
          screenWidget: screenWidget, settings: settings);
    }

    if (pageType == PageType.modal) {
      return EnsemblePageRouteBuilder(
        child: ModalScreen(screenWidget: screenWidget),
        transitionType: transitionType ?? PageTransitionType.bottomToTop,
        alignment: alignment ?? Alignment.center,
        fullscreenDialog: true,
        opaque: false,
        duration: Duration(milliseconds: duration ?? 250),
        barrierDismissible: true,
        barrierColor: Colors.black54,
        settings: settings,
      );
    } else {
      return EnsemblePageRouteBuilder(
        child: screenWidget,
        transitionType: transitionType ?? PageTransitionType.fade,
        alignment: alignment ?? Alignment.center,
        duration: Duration(milliseconds: duration ?? 250),
        settings: settings,
      );
    }
  }
}

enum RouteOption { replaceCurrentScreen, clearAllScreens }
