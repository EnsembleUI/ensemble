import 'dart:async';
import 'dart:io';

import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble_ts_interpreter/invokables/invokablepromises.dart';
import 'package:ensemble_ts_interpreter/parser/newjs_interpreter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:yaml/yaml.dart';

class _FakeResponse extends Response {
  _FakeResponse(dynamic responseBody, int status, bool okay) {
    body = responseBody;
    statusCode = status;
    isOkay = okay;
    // The real HTTP provider always sets a terminal state.
    apiState = okay ? APIState.success : APIState.error;
  }
}

/// Provider returning a canned response, or throwing, per API name. An API with
/// an entry in [pending] only answers when the test completes it.
class _FakeProvider extends APIProvider {
  final Map<String, Response> responses = {};
  final Map<String, Completer<Response>> pending = {};
  final Set<String> throwing = {};
  final List<String> calls = [];

  @override
  Future<void> init(String appId, Map<String, dynamic> config) async {}

  @override
  Future<Response> invokeApi(BuildContext context, YamlMap api,
      DataContext eContext, String apiName) async {
    calls.add(apiName);
    if (throwing.contains(apiName)) throw Exception('network down');
    if (pending.containsKey(apiName)) return pending[apiName]!.future;
    return responses[apiName]!;
  }

  @override
  Future<Response> invokeMockAPI(DataContext eContext, dynamic mock) async =>
      _FakeResponse(null, 200, true);

  @override
  APIProvider clone() => _FakeProvider();

  @override
  dispose() {}
}

/// YAML-defined handlers that record each run in ensemble.storage.
YamlMap _countingApi(String counter, {required bool onError}) {
  final handler = {
    'executeCode': {
      'body':
          'ensemble.storage.$counter = (ensemble.storage.$counter || 0) + 1;'
    }
  };
  return YamlMap.wrap({
    'type': 'fake',
    'url': 'https://example.com/$counter',
    onError ? 'onError' : 'onResponse': handler,
  });
}

Future<(ScopeManager, BuildContext)> _pumpScope(
    WidgetTester tester, _FakeProvider fake) async {
  late ScopeManager scope;
  await tester.pumpWidget(APIProviders(
    providers: {'fake': fake},
    child: MaterialApp(
      home: Builder(builder: (context) {
        final apis = <String, YamlMap>{
          for (final name in ['okApi', 'failApi', 'brokenApi', 'slowApi'])
            name: YamlMap.wrap(
                {'type': 'fake', 'url': 'https://example.com/$name'}),
          'handledOkApi': _countingApi('okHits', onError: false),
          'handledFailApi': _countingApi('errorHits', onError: true),
          'ignoredCallApi': _countingApi('ignoredHits', onError: false),
        };
        scope = ScopeManager(
          DataContext(buildContext: context),
          PageData(apiMap: apis),
        );
        for (final name in apis.keys) {
          scope.dataContext.addInvokableContext(name, APIResponse());
        }
        return DataScopeWidget(
            scopeManager: scope, child: const SizedBox(width: 1, height: 1));
      }),
    ),
  ));
  return (scope, tester.element(find.byType(SizedBox)));
}

/// Runs [code] (which must end by calling an async function) and awaits it.
/// Uses a child context built from [ctx] (below the DataScopeWidget), the same
/// way ExecuteCodeAction does in production.
Future<dynamic> _runAsync(
    ScopeManager scope, BuildContext ctx, String code) async {
  final dataContext =
      scope.dataContext.createChildContext(newBuildContext: ctx);
  final result = dataContext.evalProgram(JSInterpreter.parseCode(code), code);
  return result is JSPromise ? await result.toFuture() : result;
}

void main() {
  late Directory storageDir;
  final secureValues = <String, String>{};
  var failSecureRead = false;
  const secureChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    storageDir = await Directory.systemTemp.createTemp('ensemble-js-api-');
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        pathChannel, (_) async => storageDir.path);
    messenger.setMockMethodCallHandler(secureChannel, (call) async {
      final key = call.arguments['key'];
      if (call.method == 'read') {
        if (failSecureRead) throw PlatformException(code: 'storage_down');
        return secureValues[key];
      }
      if (call.method == 'readAll') return secureValues;
      return null;
    });
    await GetStorage.init();
  });

  tearDownAll(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'), null);
    messenger.setMockMethodCallHandler(secureChannel, null);
    try {
      await storageDir.delete(recursive: true);
    } on FileSystemException {
      // GetStorage keeps its file open on Windows; the OS temp cleaner handles it.
    }
  });

  testWidgets('await ensemble.invokeAPI returns the successful response',
      (tester) async {
    final fake = _FakeProvider()
      ..responses['okApi'] = _FakeResponse({'owner': true}, 200, true);
    final (scope, ctx) = await _pumpScope(tester, fake);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        const r = await ensemble.invokeAPI('okApi', {});
        return r.isSuccess + ':' + r.statusCode + ':' + r.body.owner;
      }
      run();
    '''));

    expect(result, 'true:200:true');
    expect(fake.calls, ['okApi']);
    scope.dispose();
  });

  testWidgets('non-2xx response resolves with isError instead of throwing',
      (tester) async {
    final fake = _FakeProvider()
      ..responses['failApi'] = _FakeResponse({'error': 'no'}, 403, false);
    final (scope, ctx) = await _pumpScope(tester, fake);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        const r = await ensemble.invokeAPI('failApi');
        return r.isError + ':' + r.statusCode;
      }
      run();
    '''));

    expect(result, 'true:403');
    scope.dispose();
  });

  testWidgets('provider exception and unknown API resolve to an error response',
      (tester) async {
    final fake = _FakeProvider()..throwing.add('brokenApi');
    final (scope, ctx) = await _pumpScope(tester, fake);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        const a = await ensemble.invokeAPI('brokenApi');
        const b = await ensemble.invokeAPI('doesNotExist');
        return a.isError + ':' + b.isError + ':' + a.statusCode + ':' + b.statusCode;
      }
      run();
    '''));

    // provider failure keeps the framework's HTTP 500 convention; a failure
    // before any request is made (unknown API) has no status code
    expect(result, 'true:true:500:null');
    expect(fake.calls, ['brokenApi'], reason: 'provider must really be called');
    scope.dispose();
  });

  testWidgets('ensemble.readKeychain resolves to the value or null',
      (tester) async {
    secureValues['adminPassword'] = 'secret';
    final fake = _FakeProvider();
    final (scope, ctx) = await _pumpScope(tester, fake);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        const found = await ensemble.readKeychain('adminPassword');
        const viaMap = await ensemble.readKeychain({key: 'adminPassword'});
        const missing = await ensemble.readKeychain('nope');
        return found + ':' + viaMap + ':' + (missing === null || missing === undefined);
      }
      run();
    '''));

    expect(result, 'secret:secret:true');
    scope.dispose();
  });

  testWidgets('storage failure rejects readKeychain; allSettled tolerates it',
      (tester) async {
    final (scope, ctx) = await _pumpScope(tester, _FakeProvider());
    failSecureRead = true;
    addTearDown(() => failSecureRead = false);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        var s = await Promise.allSettled([ensemble.readKeychain('adminPassword')]);
        return s[0].status;
      }
      run();
    '''));

    expect(result, 'rejected');
    scope.dispose();
  });

  group('backward compatibility', () {
    testWidgets('a call whose result is ignored still invokes the API once',
        (tester) async {
      final fake = _FakeProvider()
        ..responses['ignoredCallApi'] = _FakeResponse({'a': 1}, 200, true);
      final (scope, ctx) = await _pumpScope(tester, fake);

      await tester.runAsync(() async {
        await _runAsync(scope, ctx, "ensemble.invokeAPI('ignoredCallApi');");
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });

      expect(fake.calls, ['ignoredCallApi']);
      final hits = await tester.runAsync(
          () => _runAsync(scope, ctx, 'ensemble.storage.ignoredHits'));
      expect(hits, 1, reason: 'the API onResponse must run exactly once');
      scope.dispose();
    });

    testWidgets('YAML onResponse still runs when the result is awaited',
        (tester) async {
      final fake = _FakeProvider()
        ..responses['handledOkApi'] = _FakeResponse({'a': 1}, 200, true);
      final (scope, ctx) = await _pumpScope(tester, fake);

      final result = await tester.runAsync(() async {
        final r = await _runAsync(scope, ctx, '''
          async function run() {
            var r = await ensemble.invokeAPI('handledOkApi');
            return r.statusCode;
          }
          run();
        ''');
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return r;
      });

      expect(result, 200);
      final hits = await tester
          .runAsync(() => _runAsync(scope, ctx, 'ensemble.storage.okHits'));
      expect(hits, 1);
      scope.dispose();
    });

    testWidgets('YAML onError still runs and JS gets the same error response',
        (tester) async {
      final fake = _FakeProvider()
        ..responses['handledFailApi'] = _FakeResponse({'e': 1}, 403, false);
      final (scope, ctx) = await _pumpScope(tester, fake);

      final result = await tester.runAsync(() async {
        final r = await _runAsync(scope, ctx, '''
          async function run() {
            var r = await ensemble.invokeAPI('handledFailApi');
            return r.isError + ':' + r.statusCode;
          }
          run();
        ''');
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return r;
      });

      expect(result, 'true:403');
      final hits = await tester
          .runAsync(() => _runAsync(scope, ctx, 'ensemble.storage.errorHits'));
      expect(hits, 1);
      scope.dispose();
    });
  });

  testWidgets('awaited APIs run one after the other', (tester) async {
    final fake = _FakeProvider()
      ..responses['okApi'] = _FakeResponse({'n': 'first'}, 200, true)
      ..responses['failApi'] = _FakeResponse({'n': 'second'}, 200, true);
    final (scope, ctx) = await _pumpScope(tester, fake);

    final result = await tester.runAsync(() => _runAsync(scope, ctx, '''
      async function run() {
        var a = await ensemble.invokeAPI('okApi');
        var b = await ensemble.invokeAPI('failApi');
        return a.body.n + ',' + b.body.n;
      }
      run();
    '''));

    expect(result, 'first,second');
    expect(fake.calls, ['okApi', 'failApi']);
    scope.dispose();
  });

  testWidgets('executeCode waits for its Promise before onComplete',
      (tester) async {
    final fake = _FakeProvider();
    final (scope, ctx) = await _pumpScope(tester, fake);

    final action = ExecuteCodeAction.fromYaml(
        payload: YamlMap.wrap({
      'body': '''
        async function run() {
          var r = await ensemble.invokeAPI('slowApi');
          ensemble.storage.afterApi = r.statusCode;
        }
        run();
      ''',
      'onComplete': {
        'executeCode': {
          'body':
              'ensemble.storage.completeRan = (ensemble.storage.completeRan || 0) + 1;'
        }
      },
    }));

    await tester.runAsync(() async {
      final slow = Completer<Response>();
      fake.pending['slowApi'] = slow;
      final execution = ScreenController().executeAction(ctx, action);
      await Future<void>.delayed(Duration.zero);
      expect(fake.calls, ['slowApi']);
      expect(
          await _runAsync(scope, ctx,
              "ensemble.storage.completeRan + ':' + ensemble.storage.afterApi"),
          'null:null');
      slow.complete(_FakeResponse(null, 200, true));
      await execution;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(await _runAsync(scope, ctx, 'ensemble.storage.afterApi'), 200);
      expect(await _runAsync(scope, ctx, 'ensemble.storage.completeRan'), 1);
    });
    scope.dispose();
  });

  testWidgets('executeCode reports rejected Promises and completes once',
      (tester) async {
    final (scope, ctx) = await _pumpScope(tester, _FakeProvider());
    final errors = <FlutterErrorDetails>[];
    final previousHandler = FlutterError.onError;
    final action = ExecuteCodeAction.fromYaml(
        payload: YamlMap.wrap({
      'body': "Promise.reject('async failure');",
      'onComplete': {
        'executeCode': {
          'body':
              'ensemble.storage.rejectedComplete = (ensemble.storage.rejectedComplete || 0) + 1;'
        }
      },
    }));
    try {
      FlutterError.onError = errors.add;
      await tester.runAsync(() async {
        await ScreenController().executeAction(ctx, action);
        expect(await _runAsync(scope, ctx, 'ensemble.storage.rejectedComplete'),
            1);
      });
      expect(errors, hasLength(1));
      expect(errors.single.exception.toString(), contains('async failure'));
    } finally {
      FlutterError.onError = previousHandler;
      scope.dispose();
    }
  });

  testWidgets('ordered actions wait for executeCode Promise settlement',
      (tester) async {
    final fake = _FakeProvider();
    final (scope, ctx) = await _pumpScope(tester, fake);
    final action = EnsembleAction.from(YamlMap.wrap({
      'executeActionGroup': {
        'executeInOrder': true,
        'actions': [
          {
            'executeCode': {
              'body':
                  "async function run() { await ensemble.invokeAPI('slowApi'); ensemble.storage.firstDone = true; } run();"
            }
          },
          {
            'executeCode': {
              'body':
                  'ensemble.storage.secondDone = ensemble.storage.firstDone;'
            }
          },
        ],
      },
    }))!;
    await tester.runAsync(() async {
      final slow = Completer<Response>();
      fake.pending['slowApi'] = slow;
      await ScreenController().executeAction(ctx, action);
      await Future<void>.delayed(Duration.zero);
      expect(fake.calls, ['slowApi']);
      expect(
          await _runAsync(scope, ctx, 'ensemble.storage.secondDone'), isNull);
      slow.complete(_FakeResponse(null, 200, true));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(
          await _runAsync(scope, ctx, 'ensemble.storage.secondDone'), isTrue);
    });
    scope.dispose();
  });

  testWidgets('a request that finishes after the page is gone still resolves',
      (tester) async {
    final slow = Completer<Response>();
    final fake = _FakeProvider()..pending['slowApi'] = slow;
    final (scope, ctx) = await _pumpScope(tester, fake);

    final future = NativeInvokable(ctx).invokeAPI('slowApi');
    scope.dispose();
    await tester.pumpWidget(const MaterialApp(home: Placeholder()));

    slow.complete(_FakeResponse({'late': true}, 200, true));
    final response = await tester.runAsync(() => future);

    expect(response!.getters()['statusCode']!(), 200);
    expect(response.getters()['isSuccess']!(), isTrue);
  });
}
