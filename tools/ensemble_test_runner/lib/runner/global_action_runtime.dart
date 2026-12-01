import 'dart:async';

import 'package:ensemble/action/action_execution_interceptor.dart';
import 'package:ensemble/action/execute_action.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:flutter/widgets.dart';

/// Executes one global action and records observations for the attempt.
class GlobalActionRuntime extends ActionExecutionInterceptor {
  final calls = <Map<String, dynamic>>[];
  final events = <Map<String, dynamic>>[];

  final _owners = Expando<ExecuteActionAction>();
  final _responseIndexes = <String, int>{};
  final _timers = <_OwnedTimer>{};
  late final ExecuteActionAction _target;
  late final Map<String, Map<String, dynamic>> _mocks;
  int _pending = 0;
  Completer<void>? _idle;
  Object? _error;
  StackTrace? _stack;
  bool _closed = false;

  Future<void> run({
    required BuildContext context,
    required ScopeManager scope,
    required String name,
    Map<String, dynamic> inputs = const {},
    Map<String, Map<String, dynamic>> mocks = const {},
    String? expectError,
  }) async {
    final definitions = scope.pageData.actionsMap;
    if (definitions == null || !definitions.containsKey(name)) {
      throw StateError('Global action "$name" is unavailable.');
    }
    for (final dependency in mocks.keys) {
      if (dependency == name) {
        throw StateError('A test cannot mock its target action "$name".');
      }
      if (!definitions.containsKey(dependency)) {
        throw StateError('Mocked global action "$dependency" is unavailable.');
      }
    }
    _target = ExecuteActionAction(name: name, rawInputs: inputs);
    _mocks = mocks;

    // Some production callers deliberately discard their callback futures.
    // Collect their errors in the attempt's zone and wait for owned calls and
    // timers, including callbacks which start more work.
    final done = Completer<void>();
    runZonedGuarded(() async {
      try {
        await runScoped(() =>
            ScreenController().executeActionWithScope(context, scope, _target));
      } catch (error, stack) {
        _recordError(error, stack);
      }
      while (
          !_closed && _error == null && (_pending > 0 || _timers.isNotEmpty)) {
        await (_idle ??= Completer<void>()).future;
      }
      done.complete();
    }, _recordError,
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, duration, callback) {
            late final _OwnedTimer timer;
            timer = _OwnedTimer(
                parent.createTimer(zone, duration, () {
                  try {
                    if (!_closed) callback();
                  } finally {
                    timer.cancel();
                  }
                }),
                _timerFinished);
            return _own(timer);
          },
          createPeriodicTimer: (self, parent, zone, duration, callback) {
            late final _OwnedTimer timer;
            timer = _OwnedTimer(
                parent.createPeriodicTimer(zone, duration, (_) {
                  if (!_closed) callback(timer);
                }),
                _timerFinished);
            return _own(timer);
          },
        ));
    await done.future;
    close();

    if (_error != null) {
      if (expectError == null || !_error.toString().contains(expectError)) {
        Error.throwWithStackTrace(_error!, _stack!);
      }
    } else if (expectError != null) {
      throw StateError(
          'Expected "$name" to fail with "$expectError", but it completed.');
    }
  }

  void _recordError(Object error, StackTrace stack) {
    _error ??= error;
    _stack ??= stack;
    _notifyIdle();
  }

  _OwnedTimer _own(_OwnedTimer timer) {
    if (_closed) {
      timer.cancel();
    } else {
      _timers.add(timer);
    }
    return timer;
  }

  void _timerFinished(_OwnedTimer timer) {
    _timers.remove(timer);
    _notifyIdle();
  }

  void _notifyIdle() {
    if (_closed || _error != null || (_pending == 0 && _timers.isEmpty)) {
      _idle?.complete();
      _idle = null;
    }
  }

  void close() {
    _closed = true;
    for (final timer in _timers.toList()) {
      timer.cancel();
    }
    _notifyIdle();
  }

  @override
  Future<void> dispatch(BuildContext context, ScopeManager scope,
      EnsembleAction action, Future<void> Function() proceed) async {
    if (_closed) return;
    _pending++;
    try {
      if (action is DispatchEventAction && identical(_owner(scope), _target)) {
        // This is the outer caller's event. A child's success is only visible
        // here when the real parent explicitly forwards it.
        final event = action.event;
        events.add({
          'name': event.name,
          'data': scope.dataContext.eval(event.data),
          if (event.error != null) 'error': event.error,
        });
      } else {
        await runZoned(proceed, zoneValues: {_scopeKey: scope});
      }
    } catch (error, stack) {
      _recordError(error, stack);
      rethrow;
    } finally {
      _pending--;
      _notifyIdle();
    }
  }

  ExecuteActionAction? _owner(ScopeManager? scope) {
    while (scope != null) {
      final owner = _owners[scope];
      if (owner != null) return owner;
      scope = scope.parent;
    }
    return null;
  }

  static final Object _scopeKey = Object();

  @override
  ScopeManager? get currentScope => Zone.current[_scopeKey] as ScopeManager?;

  @override
  Future<void> invokeReusable(
      BuildContext context, ScopeManager scope, EnsembleAction action) async {
    if (_closed) return;
    _pending++;
    try {
      await _invoke(context, scope, action as ExecuteActionAction);
    } catch (error, stack) {
      _recordError(error, stack);
      rethrow;
    } finally {
      _pending--;
      _notifyIdle();
    }
  }

  Future<void> _invoke(BuildContext context, ScopeManager scope,
      ExecuteActionAction action) async {
    final bound = <String, dynamic>{};
    final fixture = _mocks[action.name];
    if (!identical(action, _target)) {
      calls.add({
        'name': action.name,
        'caller': _owner(scope)?.name,
        'inputs': bound,
        'mocked': fixture != null,
      });
    }
    final body = fixture == null ? null : _fixtureEvent(action, fixture);
    await action.executeDefinition(context, scope,
        replacementBody: body,
        onScopePrepared: (child) => _owners[child] = action,
        onInputBound: (name, value) => bound[name] = _snapshot(value));
  }

  _FixtureEvent _fixtureEvent(
      ExecuteActionAction action, Map<String, dynamic> fixture) {
    final name = action.name;
    final sequence = fixture['responses'];
    Map outcome = fixture;
    if (sequence is List) {
      final index = _responseIndexes[name] ?? 0;
      if (index >= sequence.length) {
        throw StateError(
            'Action "$name" was called ${index + 1} times with only ${sequence.length} mock responses.');
      }
      _responseIndexes[name] = index + 1;
      outcome = sequence[index] as Map;
    }
    final entry = (outcome['events'] as Map).entries.single;
    final fields = entry.value as Map;
    return _FixtureEvent(
        action.eventHandlers[entry.key] != null,
        EnsembleEvent(null,
            name: entry.key as String,
            data: _snapshot(fields['data']),
            error: fields['error']));
  }
}

dynamic _snapshot(dynamic value) {
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), _snapshot(item)));
  }
  if (value is List) return value.map(_snapshot).toList();
  return value;
}

/// Fixture values are literal data supplied to the caller's registered handler.
class _FixtureEvent extends EnsembleAction {
  _FixtureEvent(this.hasHandler, this.event);
  final bool hasHandler;
  final EnsembleEvent event;

  @override
  Future<dynamic> execute(BuildContext context, ScopeManager scope) async {
    if (!hasHandler) return;
    final handler = scope.dataContext.getContextById(event.name!);
    if (handler is EnsembleEventHandler) {
      await handler.handleEvent(event, context);
    }
  }
}

class _OwnedTimer implements Timer {
  _OwnedTimer(this._timer, this._onFinished);
  final Timer _timer;
  final void Function(_OwnedTimer) _onFinished;

  @override
  int get tick => _timer.tick;
  @override
  bool get isActive => _timer.isActive;
  @override
  void cancel() {
    _timer.cancel();
    _onFinished(this);
  }
}
