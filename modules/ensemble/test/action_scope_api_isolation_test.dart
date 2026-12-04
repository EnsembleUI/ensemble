import 'package:ensemble/action/action_scope_util.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:yaml/yaml.dart';

class _MockBuildContext extends Mock implements BuildContext {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

      expect(asyncCallbackScope.resolveApiMap()['actionOnly'], same(actionApi));
      expect(asyncCallbackScope.resolveApiMap()['sharedApi'], same(actionApi));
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

      expect(prepared.scope.resolveApiMap()['sharedApi'], same(actionApi));
      expect(prepared.scope.createChildScope().resolveApiMap()['sharedApi'],
          same(actionApi));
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

      expect(first.scope.resolveApiMap()['lookup'], same(firstApi));
      expect(second.scope.resolveApiMap()['lookup'], same(secondApi));
      expect(pageScope.pageData.apiMap!.containsKey('lookup'), isFalse);
    });
  });
}
