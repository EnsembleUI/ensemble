import 'package:ensemble/action/invoke_api_action.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/apiproviders/http_api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble_test_runner/mocks/test_api_provider_overlay.dart';
import 'package:ensemble_test_runner/models/ensemble_test_models.dart';
import 'package:ensemble_test_runner/runner/global_action_runtime.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

class _RecordingRuntime extends GlobalActionRuntime {
  final apiCalls = <String>[];

  @override
  Future<void> dispatch(BuildContext context, ScopeManager scope,
      EnsembleAction action, Future<void> Function() proceed) {
    if (action is InvokeAPIAction) apiCalls.add(action.apiName);
    return super.dispatch(context, scope, action, proceed);
  }
}

class _RealProvider extends HTTPAPIProvider {
  int calls = 0;

  @override
  Future<HttpResponse> invokeApi(BuildContext context, YamlMap api,
      DataContext eContext, String apiName) async {
    calls++;
    throw StateError('Real provider must not be called');
  }
}

void main() {
  testWidgets('JS API calls pass through the Test Runner and use its mocks',
      (tester) async {
    final real = _RealProvider();
    final overlay = TestApiProviderOverlay(
      delegate: real,
      mocks: {
        'awaited': MockAPIResponse(body: {'value': 'mocked'}),
        'ignored': MockAPIResponse(body: {'value': 'ignored'}),
      },
    );
    final key = GlobalKey();
    await tester.pumpWidget(APIProviders(
        providers: {'http': overlay}, child: SizedBox.shrink(key: key)));
    final context = key.currentContext!;
    final scope = ScopeManager(
      DataContext(buildContext: context),
      PageData(
        apiMap: {
          for (final name in ['awaited', 'ignored'])
            name: YamlMap.wrap(
                {'type': 'http', 'url': 'https://example.test/$name'}),
        },
        actionsMap: {
          'target': YamlMap.wrap({
            'body': {
              'executeCode': {
                'body': """
                  async function run() {
                    var response = await ensemble.invokeAPI('awaited');
                    if (response.body.value !== 'mocked') throw 'Wrong mock response';
                    ensemble.invokeAPI('ignored');
                  }
                  run();
                """,
              }
            }
          }),
        },
      ),
    );
    for (final name in ['awaited', 'ignored']) {
      scope.dataContext.addInvokableContext(name, APIResponse());
    }
    final runtime = _RecordingRuntime();
    try {
      await tester.runAsync(
          () => runtime.run(context: context, scope: scope, name: 'target'));
      expect(runtime.apiCalls, ['awaited', 'ignored']);
      expect(overlay.calls.map((call) => call.name), ['awaited', 'ignored']);
      expect(overlay.calls.every((call) => call.mocked == true), isTrue);
      expect(real.calls, 0);
    } finally {
      runtime.close();
      scope.dispose();
    }
  });
}
