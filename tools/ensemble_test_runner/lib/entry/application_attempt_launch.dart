import 'package:ensemble/ensemble.dart';
import 'package:ensemble_test_runner/application/application_test_driver.dart';
import 'package:ensemble_test_runner/application/standalone_ensemble_test_driver.dart';
import 'package:ensemble_test_runner/runner/app_session_snapshot.dart';
import 'package:ensemble_test_runner/runner/ensemble_test_context.dart';
import 'package:ensemble_test_runner/runner/ensemble_test_harness.dart';
import 'package:ensemble_test_runner/runner/global_action_launch.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TestApplicationHandle> launchApplicationAttempt({
  required WidgetTester tester,
  required ApplicationTestDriver driver,
  required EnsembleTestContext context,
  required TestLaunchContext launchContext,
  required void Function(Future<void> Function()) registerCleanup,
}) {
  if (context.testCase.action != null &&
      driver is! StandaloneEnsembleTestDriver) {
    return _launchHostGlobalAction(
      tester: tester,
      context: context,
      registerCleanup: registerCleanup,
    );
  }
  if (driver is AttemptStateApplicationTestDriver<EnsembleTestContext>) {
    return (driver as AttemptStateApplicationTestDriver<EnsembleTestContext>)
        .launchWithAttemptState(tester, launchContext, context);
  }
  return driver.launch(tester, launchContext);
}

/// Provides an isolated copy of host configuration for one action attempt.
/// Registered cleanup also covers exceptions during bootstrap or invocation.
Future<TestApplicationHandle> _launchHostGlobalAction({
  required WidgetTester tester,
  required EnsembleTestContext context,
  required void Function(Future<void> Function()) registerCleanup,
}) async {
  final hostConfig = Ensemble().getConfig();
  if (hostConfig == null) {
    throw StateError(
      'Global action test "${context.testCase.id}" requires Ensemble initialization '
      'in ApplicationTestDriver.prepareTest.',
    );
  }
  final previous = Ensemble().getConfig() ?? hostConfig;
  final actionConfig = EnsembleConfig(
    definitionProvider: hostConfig.definitionProvider,
    account: hostConfig.account,
    services: hostConfig.services,
    signInServices: hostConfig.signInServices,
    envOverrides: {...?hostConfig.envOverrides},
    appBundle: hostConfig.appBundle,
    apiProviders: {...?hostConfig.apiProviders},
  );
  registerCleanup(() async => Ensemble().setEnsembleConfig(previous));
  Ensemble().setEnsembleConfig(actionConfig);
  await context.runtime.runAsyncWithConsoleCapture(tester, () async {
    EnsembleTestHarness.requirePhysicalDeviceStorageAcknowledgment();
    await Ensemble().initManagers();
    final snapshot = await AppSessionSnapshot.capture();
    registerCleanup(() async {
      await context.runtime
          .runAsyncWithConsoleCapture(tester, snapshot.restore);
    });
    if (actionConfig.appBundle == null) await actionConfig.updateAppBundle();
    EnsembleTestHarness.installTestApiOverlay(actionConfig, context.apiOverlay);
    await applyTestBootstrap(actionConfig, context.setup);
  });
  await runGlobalActionAttempt(tester, context, actionConfig);
  return StandaloneEnsembleApplicationHandle(
    context: context,
    configDescription: {'action': context.testCase.action!.name},
    ownsNavigationFlow: false,
  );
}
