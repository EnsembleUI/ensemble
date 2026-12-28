import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/stub/network_info.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';

/// Ensemble action that requests access to the local network, which Android 17+
/// requires. The prompt is skipped when access is already granted or not needed.
///
/// Use `checkPermission` with type `localNetwork` to read the status without
/// prompting.
class RequestLocalNetworkPermissionAction extends EnsembleAction {
  /// Action executed when access is granted or not required.
  final EnsembleAction? onAuthorized;
  /// Action executed when permission is denied.
  final EnsembleAction? onDenied;
  /// Action executed when the prompt is dismissed without an answer. Falls back
  /// to [onDenied].
  final EnsembleAction? onNotDetermined;
  /// Action executed when the permission can't be requested, e.g. the module is
  /// disabled or the manifest entry is missing.
  final EnsembleAction? onError;

  /// Creates a [RequestLocalNetworkPermissionAction] action.
  RequestLocalNetworkPermissionAction(
      {super.initiator,
      this.onAuthorized,
      this.onDenied,
      this.onNotDetermined,
      this.onError});

  /// Creates a [RequestLocalNetworkPermissionAction] from a YAML or map action payload.
  factory RequestLocalNetworkPermissionAction.fromYaml(
      {Invokable? initiator, Map? payload}) {
    return RequestLocalNetworkPermissionAction(
      initiator: initiator,
      onAuthorized:
          EnsembleAction.from(payload?['onAuthorized'], initiator: initiator),
      onDenied: EnsembleAction.from(payload?['onDenied'], initiator: initiator),
      onNotDetermined: EnsembleAction.from(payload?['onNotDetermined'],
          initiator: initiator),
      onError: EnsembleAction.from(payload?['onError'], initiator: initiator),
    );
  }

  /// Runs this action and dispatches the callback matching the user's answer.
  @override
  Future<dynamic> execute(
      BuildContext context, ScopeManager scopeManager) async {
    EnsembleAction? callback;
    EnsembleEvent event;
    try {
      final status =
          await GetIt.I<NetworkInfoManager>().requestLocalNetworkPermission();
      event = EnsembleEvent(initiator, data: {'status': status.name});
      switch (status.isAuthorized) {
        case true:
          callback = onAuthorized;
        case false:
          callback = onDenied;
        case null:
          callback = onNotDetermined ?? onDenied;
      }
    } catch (e) {
      if (onError == null) rethrow;
      callback = onError;
      event = EnsembleEvent(initiator,
          error: e.toString(), data: {'status': 'error'});
    }

    if (callback != null && context.mounted) {
      return ScreenController().executeActionWithScope(
          context, scopeManager, callback,
          event: event);
    }
  }
}
