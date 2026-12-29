import 'package:ensemble_test_runner/models/ensemble_test_models.dart';

/// Parses an invocation after substituting scenario values. The pre-expansion
/// metadata pass also uses this parser, and can defer a typed placeholder.
GlobalActionTest parseGlobalAction(dynamic value, String location,
    {bool template = false}) {
  final map = _map(value, '$location.action');
  _keys(map, {'name', 'inputs', 'expectError'}, '$location.action');
  final name = _name(map['name'], '$location.action.name');
  final inputs = map['inputs'];
  bool deferred(dynamic v) =>
      template && v is String && v.startsWith(r'${scenario.');
  if (map.containsKey('inputs') && !deferred(inputs)) {
    _map(inputs, '$location.action.inputs');
  }
  if (map.containsKey('expectError')) {
    _name(map['expectError'], '$location.action.expectError');
  }
  return GlobalActionTest(
      name: name,
      inputs: inputs is Map ? Map<String, dynamic>.from(inputs) : const {},
      expectError: map['expectError']);
}

/// Validates the wire-compatible mock used by the runtime dispatcher.
Map<String, dynamic> parseActionMock(dynamic value, String location) {
  final fixture = _map(value, location);
  if (fixture.length != 1)
    _invalid(location, 'requires either events or responses');
  void outcome(dynamic value, String path) {
    final map = _map(value, path);
    _keys(map, {'events'}, path);
    final events = _map(map['events'], '$path.events');
    if (events.length != 1)
      _invalid('$path.events', 'requires exactly one event name');
    _name(events.keys.single, '$path.events');
    final payload =
        _map(events.values.single, '$path.events.${events.keys.single}');
    _keys(payload, {'data'}, '$path.events.${events.keys.single}');
  }

  if (fixture.containsKey('responses')) {
    final responses = fixture['responses'];
    if (responses is! List || responses.isEmpty)
      _invalid('$location.responses', 'must be a non-empty list');
    for (var i = 0; i < responses.length; i++) {
      outcome(responses[i], '$location.responses[$i]');
    }
  } else {
    outcome(fixture, location);
  }
  return fixture;
}

void validateActionTestSteps(
    EnsembleTestCase test, TestMocks mocks, String id) {
  final action = test.action;
  final script = test.script;
  if (script != null && script.trim().isEmpty) {
    _invalid(id, 'script must be a non-empty string');
  }
  if (action != null && mocks.actions.containsKey(action.name)) {
    _invalid(id, 'cannot mock the target global action "${action.name}"');
  }
  for (final step in flattenTestSteps(test.steps)) {
    final keys = switch (step.type) {
      'expectFunctionResult' => {'function', 'args', 'equals'},
      'expectActionCalled' => {'name', 'times', 'inputs'},
      'expectActionNotCalled' => {'name', 'inputs'},
      'expectActionEvent' => {'name', 'data'},
      _ => null,
    };
    final path = '$id.steps.${step.type}';
    if (keys == null) {
      if ((action != null || script != null) &&
          !actionAssertionSteps.contains(step.type))
        _invalid(path, 'is unavailable in a screen-independent test');
      continue;
    }
    if (step.type == 'expectFunctionResult') {
      if (script == null) _invalid(path, 'requires a script test');
      _keys(step.args, keys, path);
      _name(step.args['function'], '$path.function');
      if (step.args['args'] is! List) _invalid('$path.args', 'must be a list');
      if (flattenTestSteps(test.steps)
              .where((candidate) => candidate.type == 'expectFunctionResult')
              .length !=
          1) {
        _invalid(id, 'requires exactly one expectFunctionResult step');
      }
      continue;
    }
    if (action == null) _invalid(path, 'requires a global action test');
    _keys(step.args, keys, path);
    _name(step.args['name'], '$path.name');
    if (step.args.containsKey('times')) {
      final times = step.args['times'];
      if (times is! int || times < 0)
        _invalid('$path.times', 'must be a non-negative integer');
    }
    for (final key in ['inputs', 'payload']) {
      if (step.args.containsKey(key)) _map(step.args[key], '$path.$key');
    }
  }
}

const actionAssertionSteps = {
  'expectApiCalled',
  'expectApiNotCalled',
  'expectApiCallOrder',
  'expectLastApiCall',
  'expectStorage',
  'expectConsoleLog',
  'expectNoConsoleErrors',
  'expectError',
  'expectNoErrors',
  'group',
  'repeat',
  'optional'
};

Never _invalid(String field, String message) =>
    throw EnsembleTestFailure('$field $message');
String _name(dynamic value, String path) {
  if (value is! String || value.trim().isEmpty)
    _invalid(path, 'must be a non-empty string');
  return value;
}

Map<String, dynamic> _map(dynamic value, String path) {
  if (value is! Map || value.keys.any((key) => key is! String))
    _invalid(path, 'must be a map with string keys');
  return Map<String, dynamic>.from(value);
}

void _keys(Map map, Set<String> allowed, String path) {
  for (final key in map.keys) {
    if (!allowed.contains(key))
      _invalid('$path.$key', 'is not a supported field');
  }
}
