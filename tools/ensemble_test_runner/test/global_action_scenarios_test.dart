import 'dart:io';

import 'package:ensemble_test_runner/discovery/ensemble_test_execution_planner.dart';
import 'package:ensemble_test_runner/models/ensemble_test_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'Global action scenarios preserve typed mocks and counts through device expansion',
      () async {
    final content =
        File('example/ensemble/apps/helloApp/tests/load_profile.test.yaml')
            .readAsStringSync();
    final definitions =
        await EnsembleTestExecutionPlanner.parseDefinitionsForTest(
      'tests/load_profile.test.yaml',
      content,
      suiteDevices: const [
        TestDeviceTarget(id: 'phone', platform: 'android', model: 'phone'),
        TestDeviceTarget(id: 'tablet', platform: 'ios', model: 'tablet'),
      ],
    );
    expect(definitions, hasLength(6));
    final saved = definitions.first.testCase;
    expect(saved.id, 'load_profile[cached_profile][phone]');
    expect(saved.action!.name, 'loadProfile');
    expect(saved.mocks.actions['readCachedProfile']!['events'], {
      'onSuccess': {
        'data': {'displayName': 'Ada', 'locale': 'en'}
      },
    });
    expect(saved.steps[3].args['times'], 0);
    expect(definitions[2].testCase.steps.last.args['name'], 'onError');
  });

  test('malformed scenario mock identifies its expanded case', () async {
    await expectLater(
      EnsembleTestExecutionPlanner.parseDefinitionsForTest(
          'tests/action.test.yaml', r'''
id: login
action: {name: login}
scenarios:
  - id: invalid
    vars: {outcome: wrong}
mocks:
  actions:
    readCachedProfile:
      events: ${scenario.outcome}
steps:
  - expectActionEvent: {name: onSuccess}
'''),
      throwsA(isA<EnsembleTestFailure>().having(
          (e) => e.toString(), 'diagnostic', contains('login[invalid]'))),
    );
  });
}
