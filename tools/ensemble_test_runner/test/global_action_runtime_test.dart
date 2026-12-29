import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble_test_runner/runner/global_action_runtime.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

const profileActions = r'''
loadProfile:
  body:
    executeAction:
      name: readCachedProfile
      events:
        onSuccess:
          executeAction:
            name: validateProfile
            inputs:
              displayName: ${event.data.displayName}
              locale: ${event.data.locale}
            events:
              onSuccess:
                dispatchEvent: {onSuccess: {}}
        onError:
          executeAction:
            name: fetchProfile
            events:
              onSuccess:
                executeAction:
                  name: saveProfile
                  events:
                    onSuccess:
                      dispatchEvent: {onSuccess: {}}
              onError:
                dispatchEvent:
                  onError:
                    data: {reason: "${event.data.reason}"}
readCachedProfile:
  body: {invokeAPI: {name: forbidden}}
validateProfile:
  inputs: [displayName, locale]
  body: {invokeAPI: {name: forbidden}}
fetchProfile:
  body: {invokeAPI: {name: forbidden}}
saveProfile:
  body: {invokeAPI: {name: forbidden}}
''';

Map<String, dynamic> emit(String name, [Map<String, dynamic>? data]) => {
      'events': {
        name: {if (data != null) 'data': data}
      }
    };

Future<({GlobalActionRuntime runtime, Future<void> done})> start(
    WidgetTester tester, String definitions, String target,
    {Map<String, Map<String, dynamic>> mocks = const {},
    String? expectError}) async {
  final key = GlobalKey();
  await tester.pumpWidget(SizedBox.shrink(key: key));
  final context = key.currentContext!;
  final scope = ScopeManager(DataContext(buildContext: context),
      PageData(actionsMap: Map<String, YamlMap>.from(loadYaml(definitions))));
  final runtime = GlobalActionRuntime();
  addTearDown(() {
    runtime.close();
    scope.dispose();
  });
  final done = runtime.run(
      context: context,
      scope: scope,
      name: target,
      mocks: mocks,
      expectError: expectError);
  return (runtime: runtime, done: done);
}

void main() {
  testWidgets('cached profile fields bind to the validation call',
      (tester) async {
    final run = await start(tester, profileActions, 'loadProfile', mocks: {
      'readCachedProfile':
          emit('onSuccess', {'displayName': 'Ada', 'locale': 'en'}),
      'validateProfile': emit('onSuccess')
    });
    await run.done;
    expect(run.runtime.calls.map((call) => call['name']),
        ['readCachedProfile', 'validateProfile']);
    expect(run.runtime.calls.last['inputs'],
        {'displayName': 'Ada', 'locale': 'en'});
    expect(run.runtime.calls.last['caller'], 'loadProfile');
    expect(run.runtime.events.single['name'], 'onSuccess');
  });

  for (final success in [false, true]) {
    testWidgets(
        'fetching ${success ? 'saves the profile' : 'propagates errors'}',
        (tester) async {
      final run = await start(tester, profileActions, 'loadProfile', mocks: {
        'readCachedProfile': emit('onError'),
        'fetchProfile': success
            ? emit('onSuccess')
            : emit('onError', {'reason': 'service_unavailable'}),
        'saveProfile': emit('onSuccess'),
      });
      await run.done;
      expect(run.runtime.calls.map((call) => call['name']), [
        'readCachedProfile',
        'fetchProfile',
        if (success) 'saveProfile',
      ]);
      expect(
          run.runtime.events.single['name'], success ? 'onSuccess' : 'onError');
      if (!success)
        expect(run.runtime.events.single['data'],
            {'reason': 'service_unavailable'});
    });
  }

  testWidgets(
      'script child runs in its caller scope and a swallowed event stays private',
      (tester) async {
    final run = await start(
        tester,
        r'''
root:
  body:
    executeAction:
      name: child
      inputs: {value: 19}
child:
  inputs: [value]
  body:
    executeCode:
      body: |
        ensemble.executeAction({name: "grandchild", inputs: {parameter: value}});
grandchild:
  inputs: [parameter]
  body: {invokeAPI: {name: unreachable}}
''',
        'root',
        mocks: {'grandchild': emit('onSuccess')});
    await run.done;
    expect(run.runtime.calls.last['caller'], 'child');
    expect(run.runtime.calls.last['inputs'], {'parameter': 19});
    expect(run.runtime.events, isEmpty);
  });

  testWidgets('each attempt consumes an independent retry sequence',
      (tester) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final run = await start(
          tester,
          '''
root:
  body:
    executeAction:
      name: request
      events:
        onError:
          executeAction:
            name: request
            events:
              onSuccess:
                dispatchEvent: {onSuccess: {}}
request:
  body: {invokeAPI: {name: unreachable}}
''',
          'root',
          mocks: {
            'request': {
              'responses': [emit('onError'), emit('onSuccess')]
            }
          });
      await run.done;
      expect(run.runtime.calls.length, 2);
      expect(run.runtime.events.single['name'], 'onSuccess');
    }
  });

  testWidgets('waits for timer-owned callbacks', (tester) async {
    final run = await start(
        tester,
        """
root:
  body:
    startTimer:
      options: {startAfter: 1}
      onTimer:
        dispatchEvent: {finished: {}}
""",
        'root');
    await tester.pump();
    expect(run.runtime.events, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await run.done;
    expect(run.runtime.events.single['name'], 'finished');
  });

  testWidgets('a missing nested action is an expected execution error',
      (tester) async {
    final run = await start(
        tester, 'root: {body: {executeAction: {name: missing}}}', 'root',
        expectError: 'missing');
    await run.done;
    expect(run.runtime.calls.single['name'], 'missing');
  });
}
