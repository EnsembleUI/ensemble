import 'package:ensemble/ensemble.dart';
import 'package:ensemble/action/action_scope_util.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/definition_providers/provider.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:ensemble_ts_interpreter/ensemble_ts_interpreter.dart';
import 'package:ensemble_ts_interpreter/invokables/invokablepromises.dart';
import 'package:ensemble_test_runner/models/ensemble_test_models.dart';
import 'package:ensemble_test_runner/runner/ensemble_test_context.dart';
import 'package:ensemble_test_runner/actions/test_execution_config.dart';
import 'package:ensemble_test_runner/runner/event_driven_settler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:yaml/yaml.dart';

/// Loads the target script in a fresh Ensemble data context and invokes the
/// function selected by the shared expectFunctionResult assertion.
Future<void> runScriptFunctionAttempt(
  WidgetTester tester,
  EnsembleTestContext attempt,
  EnsembleConfig config,
) async {
  final script = attempt.testCase.script!;
  final parsed = config.getGlobalfunction(script);
  if (parsed == null) {
    throw EnsembleTestFailure(
      'Test "${attempt.testCase.id}" could not find script "$script".',
    );
  }
  final steps = flattenTestSteps(attempt.testCase.steps)
      .where((step) => step.type == 'expectFunctionResult')
      .toList();
  if (steps.length != 1) {
    throw EnsembleTestFailure(
      'Script test "${attempt.testCase.id}" requires exactly one expectFunctionResult step.',
    );
  }
  final args = steps.single.args;
  final name = args['function'];
  final input = args['args'];
  if (name is! String || name.isEmpty || input is! List) {
    throw EnsembleTestFailure(
      'Test "${attempt.testCase.id}" has invalid function invocation $args.',
    );
  }

  final key = GlobalKey();
  final leaf = SizedBox.shrink(key: key);
  await tester.pumpWidget(leaf);
  final buildContext = key.currentContext!;
  final actions = ActionScopeUtil.normalizeActionsMap(
    config.getResources()?[ResourceArtifactEntry.Actions.name] is Map
        ? config.getResources()![ResourceArtifactEntry.Actions.name] as Map
        : const {},
  );
  final apiResources = config.getResources()?[ResourceArtifactEntry.API.name];
  final apiMap = <String, YamlMap>{
    if (apiResources is Map)
      for (final entry in apiResources.entries)
        if (entry.key is String && entry.value is YamlMap)
          entry.key as String: entry.value as YamlMap,
  };
  final scope = ScopeManager(
    DataContext(buildContext: buildContext),
    PageData(actionsMap: actions, apiMap: apiMap),
  );
  for (final apiName in apiMap.keys) {
    scope.dataContext.addInvokableContext(apiName, APIResponse());
  }
  try {
    await tester.pumpWidget(
      APIProviders(
        providers: {
          'firebaseFunction': attempt.apiOverlay,
          'sse': attempt.apiOverlay,
          ...?config.apiProviders,
          'http': attempt.apiOverlay,
        },
        child: DataScopeWidget(scopeManager: scope, child: leaf),
      ),
    );
    final context = scope.dataContext;
    final interpreter = JSInterpreter(parsed.code, parsed.program, context);
    interpreter.evaluate();
    final function = context.getContextById(name);
    if (function is! JavascriptFunction) {
      throw EnsembleTestFailure(
        'Script "$script" does not define callable function "$name".',
      );
    }
    dynamic result = function.callWithThis(List<dynamic>.from(input));
    final Future<dynamic>? asyncResult = result is JSPromise
        ? result.toFuture()
        : result is Future
            ? result
            : null;
    final settler = EventDrivenSettler(
      tester: tester,
      hasExternalWork: () => attempt.apiOverlay.pendingLiveCallCount > 0,
      waitForExternalWork: attempt.apiOverlay.waitForLiveCalls,
    );
    if (asyncResult != null) {
      var completed = false;
      dynamic asyncValue;
      Object? asyncError;
      StackTrace? asyncStack;
      asyncResult.then<void>(
        (value) {
          asyncValue = value;
          completed = true;
        },
        onError: (Object error, StackTrace stack) {
          asyncError = error;
          asyncStack = stack;
          completed = true;
        },
      );
      await settler.waitFor(
        condition: () => completed,
        timeout: const TestExecutionConfig().defaultWaitTimeout,
      );
      if (asyncError != null) {
        Error.throwWithStackTrace(asyncError!, asyncStack!);
      }
      result = asyncValue;
    }
    await settler.settle(
        timeout: const TestExecutionConfig().defaultWaitTimeout);
    attempt.scriptFunctionResult = result;
    attempt.scriptFunctionExecuted = true;
    final missingMock = attempt.apiOverlay.missingMock;
    if (missingMock != null) throw EnsembleTestFailure(missingMock);
  } finally {
    scope.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  }
}
