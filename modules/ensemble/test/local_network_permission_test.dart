import 'package:ensemble/action/local_network_permission_action.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/stub/network_info.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:yaml/yaml.dart';

class _FakeManager extends NetworkInfoManagerStub {
  _FakeManager(this.status);

  final LocalNetworkPermissionStatus status;
  int checks = 0;
  int requests = 0;

  @override
  Future<bool?> hasLocalNetworkPermission() async {
    checks++;
    return status.isAuthorized;
  }

  @override
  Future<LocalNetworkPermissionStatus> requestLocalNetworkPermission() async {
    requests++;
    return status;
  }
}

class _RecordingAction extends EnsembleAction {
  bool executed = false;
  EnsembleEvent? event;

  @override
  Future execute(BuildContext context, ScopeManager scopeManager) async {
    executed = true;
    event = scopeManager.dataContext.contextMap['event'] as EnsembleEvent?;
  }
}

Future<(ScopeManager, BuildContext)> _pumpScope(WidgetTester tester) async {
  late ScopeManager scopeManager;
  late BuildContext actionContext;
  await tester.pumpWidget(MaterialApp(
    home: Builder(builder: (context) {
      scopeManager =
          ScopeManager(DataContext(buildContext: context), PageData());
      return DataScopeWidget(
        scopeManager: scopeManager,
        child: Builder(builder: (context) {
          actionContext = context;
          return const SizedBox();
        }),
      );
    }),
  ));
  return (scopeManager, actionContext);
}

void main() {
  tearDown(() => GetIt.I.reset());

  _FakeManager register(LocalNetworkPermissionStatus status) {
    final manager = _FakeManager(status);
    GetIt.I.registerSingleton<NetworkInfoManager>(manager);
    return manager;
  }

  testWidgets('parses from YAML', (tester) async {
    await _pumpScope(tester);
    final action = EnsembleAction.from(YamlMap.wrap({
      'requestLocalNetworkPermission': {
        'onAuthorized': {'navigateBack': null},
        'onDenied': {'navigateBack': null},
        'onNotDetermined': {'navigateBack': null},
        'onError': {'navigateBack': null},
      }
    })) as RequestLocalNetworkPermissionAction;
    expect(action.onAuthorized, isNotNull);
    expect(action.onDenied, isNotNull);
    expect(action.onNotDetermined, isNotNull);
    expect(action.onError, isNotNull);
    expect(EnsembleAction.from('requestLocalNetworkPermission'),
        isA<RequestLocalNetworkPermissionAction>());
  });

  testWidgets('is callable from JavaScript', (tester) async {
    final (_, context) = await _pumpScope(tester);
    expect(NativeInvokable(context).methods(),
        contains('requestLocalNetworkPermission'));
  });

  for (final status in LocalNetworkPermissionStatus.values) {
    for (final request in [true, false]) {
      testWidgets('${request ? 'request' : 'check'} reports ${status.name}',
          (tester) async {
        final manager = register(status);
        final (scope, context) = await _pumpScope(tester);
        final authorized = _RecordingAction();
        final denied = _RecordingAction();
        final notDetermined = _RecordingAction();

        final EnsembleAction action = request
            ? RequestLocalNetworkPermissionAction(
                onAuthorized: authorized,
                onDenied: denied,
                onNotDetermined: notDetermined)
            : CheckPermission(
                type: 'localNetwork',
                onAuthorized: authorized,
                onDenied: denied,
                onNotDetermined: notDetermined);
        await action.execute(context, scope);

        final expected = switch (status) {
          LocalNetworkPermissionStatus.granted ||
          LocalNetworkPermissionStatus.notRequired =>
            authorized,
          LocalNetworkPermissionStatus.denied ||
          LocalNetworkPermissionStatus.permanentlyDenied =>
            denied,
          LocalNetworkPermissionStatus.notDetermined => notDetermined,
        };
        for (final callback in [authorized, denied, notDetermined]) {
          expect(callback.executed, callback == expected);
          if (request && callback == expected) {
            expect(callback.event!.data, {'status': status.name});
          }
        }
        expect(manager.requests, request ? 1 : 0);
        expect(manager.checks, request ? 0 : 1);
      });
    }
  }

  testWidgets('a dismissed prompt falls back to onDenied', (tester) async {
    register(LocalNetworkPermissionStatus.notDetermined);
    final (scope, context) = await _pumpScope(tester);
    final denied = _RecordingAction();
    await RequestLocalNetworkPermissionAction(onDenied: denied)
        .execute(context, scope);
    expect(denied.event!.data, {'status': 'notDetermined'});
  });

  testWidgets('a disabled module runs onError, or throws without one',
      (tester) async {
    GetIt.I.registerSingleton<NetworkInfoManager>(NetworkInfoManagerStub());
    final (scope, context) = await _pumpScope(tester);
    final onDenied = _RecordingAction();
    final onError = _RecordingAction();

    await RequestLocalNetworkPermissionAction(
            onDenied: onDenied, onError: onError)
        .execute(context, scope);
    expect(onError.event!.error, contains('NetworkInfo module'));
    expect(onDenied.event, isNull);

    await expectLater(
        RequestLocalNetworkPermissionAction().execute(context, scope),
        throwsA(isA<ConfigError>()));
  });
}
