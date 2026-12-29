import 'dart:async';

import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:flutter/widgets.dart';

/// A scoped execution boundary for hosts running actions in isolation.
/// The normal screen runtime has no interceptor. Descendant asynchronous
/// callbacks inherit the same boundary through their Dart zone.
abstract class ActionExecutionInterceptor {
  static final Object _key = Object();

  static ActionExecutionInterceptor? get current =>
      Zone.current[_key] as ActionExecutionInterceptor?;

  T runScoped<T>(T Function() body) => runZoned(body, zoneValues: {_key: this});

  ScopeManager? get currentScope => null;

  Future<void> invokeReusable(
      BuildContext context, ScopeManager scope, EnsembleAction action);

  Future<void> dispatch(BuildContext context, ScopeManager scope,
      EnsembleAction action, Future<void> Function() proceed);
}
