import 'dart:async';
import 'dart:io';

import 'package:ensemble/action/action_scope_util.dart';
import 'package:ensemble/action/execute_action.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mockito/mockito.dart';
import 'package:yaml/yaml.dart';

class _MockBuildContext extends Mock implements BuildContext {}

class _ScopedCallbackProvider extends APIProvider {
  final Completer<Response> firstApiResponse = Completer<Response>();
  final List<String> invokedApis = [];

  @override
  Future<void> init(String appId, Map<String, dynamic> config) async {}

  @override
  Future<Response> invokeApi(
      BuildContext context, YamlMap api, DataContext eContext, String apiName) {
    invokedApis.add(apiName);
    if (apiName == 'firstApi') return firstApiResponse.future;
    return Future.value(_ScopedCallbackResponse());
  }

  @override
  Future<Response> invokeMockAPI(DataContext eContext, dynamic mock) async =>
      _ScopedCallbackResponse();

  @override
  APIProvider clone() => this;

  @override
  dispose() {}
}

class _ScopedCallbackResponse extends Response {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDir;

  setUpAll(() async {
    storageDir = await Directory.systemTemp.createTemp('action-scope-api-');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => storageDir.path);
    await GetStorage.init();
  });

  tearDownAll(() async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await storageDir.delete(recursive: true);
  });

  group('reusable action scoped APIs', () {
    late ScopeManager pageScope;
    late YamlMap pageApi;
    late YamlMap actionApi;

    setUp(() {
      pageApi = YamlMap.wrap({
        'url': 'https://example.com/page',
        'method': 'GET',
      });
      actionApi = YamlMap.wrap({
        'url': 'https://example.com/action',
        'method': 'POST',
      });

      pageScope = ScopeManager(
        DataContext(buildContext: _MockBuildContext()),
        PageData(apiMap: {'sharedApi': pageApi}),
      );
      pageScope.dataContext.addInvokableContext('sharedApi', APIResponse());
    });

    test('action APIs remain available in asynchronous child scopes', () {
      final definition = YamlMap.wrap({
        'API': {
          'actionOnly': actionApi,
          'sharedApi': actionApi,
        },
        'body': {
          'showToast': {'message': 'done'}
        },
      });

      final prepared = ActionScopeUtil.prepareScope(
        parentScope: pageScope,
        definition: definition,
        parameters: const [],
      );
      final asyncCallbackScope =
          prepared.scope.createChildScope(ephemeral: true);

      expect(
          asyncCallbackScope.resolveApiMap()['actionOnly'], equals(actionApi));
      expect(
          asyncCallbackScope.resolveApiMap()['sharedApi'], equals(actionApi));
      expect(
        asyncCallbackScope.dataContext.getContextById('sharedApi'),
        isNot(same(pageScope.dataContext.getContextById('sharedApi'))),
      );
      expect(pageScope.pageData.apiMap!['sharedApi'], same(pageApi));
      expect(pageScope.pageData.apiMap!.containsKey('actionOnly'), isFalse);
    });

    test('API name shadowing is isolated to the action and its descendants',
        () {
      final definition = YamlMap.wrap({
        'API': {'sharedApi': actionApi},
        'body': {
          'showToast': {'message': 'done'}
        },
      });

      final prepared = ActionScopeUtil.prepareScope(
        parentScope: pageScope,
        definition: definition,
        parameters: const [],
      );
      final siblingScope = pageScope.createChildScope(ephemeral: true);

      expect(prepared.scope.resolveApiMap()['sharedApi'], equals(actionApi));
      expect(prepared.scope.createChildScope().resolveApiMap()['sharedApi'],
          equals(actionApi));
      expect(siblingScope.resolveApiMap()['sharedApi'], same(pageApi));
      expect(pageScope.pageData.apiMap!['sharedApi'], same(pageApi));
    });

    test('concurrent actions with the same API name remain independent', () {
      final firstApi = YamlMap.wrap({'url': 'https://example.com/first'});
      final secondApi = YamlMap.wrap({'url': 'https://example.com/second'});

      final first = ActionScopeUtil.prepareScope(
        parentScope: pageScope,
        definition: YamlMap.wrap({
          'API': {'lookup': firstApi},
          'body': {
            'showToast': {'message': 'first'}
          },
        }),
        parameters: const [],
      );
      final second = ActionScopeUtil.prepareScope(
        parentScope: pageScope,
        definition: YamlMap.wrap({
          'API': {'lookup': secondApi},
          'body': {
            'showToast': {'message': 'second'}
          },
        }),
        parameters: const [],
      );

      expect(first.scope.resolveApiMap()['lookup'], equals(firstApi));
      expect(second.scope.resolveApiMap()['lookup'], equals(secondApi));
      expect(pageScope.pageData.apiMap!.containsKey('lookup'), isFalse);
    });

    testWidgets(
        'action-scoped API is available in another API onResponse callback',
        (tester) async {
      final provider = _ScopedCallbackProvider();
      final definition = YamlMap.wrap({
        'API': {
          'firstApi': {'type': 'scopedCallback', 'url': '/first'},
          'callbackApi': {'type': 'scopedCallback', 'url': '/callback'},
        },
        'body': {
          'invokeAPI': {
            'name': 'firstApi',
            'onResponse': {
              'invokeAPI': {'name': 'callbackApi'},
            },
          },
        },
      });
      late ScopeManager scope;
      late BuildContext context;

      await tester.pumpWidget(APIProviders(
        providers: {'scopedCallback': provider},
        child: MaterialApp(
          home: Builder(builder: (buildContext) {
            context = buildContext;
            scope = ScopeManager(
              DataContext(buildContext: buildContext),
              PageData(actionsMap: {'load': definition}),
            );
            return DataScopeWidget(
                scopeManager: scope,
                child: const SizedBox(width: 1, height: 1));
          }),
        ),
      ));

      await ExecuteActionAction(name: 'load').execute(context, scope);
      expect(provider.invokedApis, ['firstApi']);

      provider.firstApiResponse.complete(_ScopedCallbackResponse());
      await tester.pump();
      await tester.pump();

      expect(provider.invokedApis, ['firstApi', 'callbackApi']);
      scope.dispose();
    });
  });
}
