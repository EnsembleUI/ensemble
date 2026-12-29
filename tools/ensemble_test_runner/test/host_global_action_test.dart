import 'package:ensemble/ensemble.dart';
import 'package:ensemble/framework/definition_providers/provider.dart';
import 'package:ensemble/framework/storage_manager.dart';
import 'package:ensemble_test_runner/application/application_test_driver.dart';
import 'package:ensemble_test_runner/discovery/ensemble_test_execution_planner.dart';
import 'package:ensemble_test_runner/entry/application_test_entry.dart';
import 'package:ensemble_test_runner/models/ensemble_test_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  testWidgets('host and global action cases share a plan without leaking state',
      (tester) async {
    final config = EnsembleConfig(
      definitionProvider: _Provider(),
      appBundle: AppBundle(resources: {
        'Actions': {
          'reportValue': loadYaml(r'''
Action:
  body:
    dispatchEvent:
      onSuccess:
        data:
          value: ${ensemble.storage.actionFixture}
'''),
        },
      }),
    );
    final driver = _Driver(config);
    const action = EnsembleTestCase(
      id: 'action',
      action: GlobalActionTest(name: 'reportValue'),
      initialState: {
        'storage': {'actionFixture': 42}
      },
      steps: [
        TestStep(type: 'expectActionEvent', args: {
          'name': 'onSuccess',
          'data': {'value': 42},
        }),
      ],
    );
    const screen = EnsembleTestCase(id: 'screen', steps: [
      TestStep(type: 'expectVisible', args: {'id': 'host'}),
    ]);
    final result = await runApplicationTestPlan(
      driver: driver,
      tester: tester,
      mode: ExecutionMode.widget,
      plan: const EnsembleTestExecutionPlan(
        config:
            EnsembleTestConfig(screenshots: ScreenshotConfig(enabled: true)),
        ordered: [
          EnsembleTestDefinition(
              assetPath: 'action.test.yaml', testCase: action),
          EnsembleTestDefinition(
              assetPath: 'screen.test.yaml', testCase: screen),
        ],
      ),
    );
    expect(result.failedCount, 0, reason: result.toJson().toString());
    expect(driver.launched, ['screen']);
    expect(driver.prepared, ['action', 'screen']);
    expect(driver.tornDown, ['action', 'screen']);
    expect(
        result.results.first.logs
            .where((line) => line.startsWith('screenshotFrames:')),
        isEmpty);
    expect(StorageManager().read('actionFixture'), isNull);
  });
}

class _Driver implements ApplicationTestDriver {
  _Driver(this.config);

  final EnsembleConfig config;
  final launched = <String>[];
  final prepared = <String>[];
  final tornDown = <String>[];

  @override
  Future<void> setUpSuite(TestSuiteContext context) async {}

  @override
  Future<void> prepareTest(TestLaunchContext context) async {
    prepared.add(context.testId);
    Ensemble().setEnsembleConfig(config);
  }

  @override
  Future<TestApplicationHandle> launch(
      WidgetTester tester, TestLaunchContext context) async {
    launched.add(context.testId);
    await tester.pumpWidget(
        const SizedBox(key: ValueKey('host'), width: 40, height: 40));
    return _Handle();
  }

  @override
  Future<void> tearDownTest(WidgetTester tester, TestLaunchContext context,
      TestApplicationHandle? handle) async {
    tornDown.add(context.testId);
    await tester.pumpWidget(const SizedBox.shrink());
  }

  @override
  Future<void> tearDownSuite() async {}
}

class _Handle implements TestApplicationHandle {
  @override
  ApplicationTestServices get services => const ApplicationTestServices();
}

class _Provider implements DefinitionProvider {
  @override
  Map<String, String> getSecrets() => {};
  @override
  UserAppConfig? getAppConfig() => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
