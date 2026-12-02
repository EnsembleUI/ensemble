import 'package:ensemble/action/action_execution_interceptor.dart';
import 'package:ensemble/action/action_scope_util.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';
import 'package:flutter/cupertino.dart';
import 'package:yaml/yaml.dart';

/// Execute a named reusable Action defined under the page-level `Actions:` block and in the app's `actions` directory.
class ExecuteActionAction extends EnsembleAction {
  /// Creates a [ExecuteActionAction] action.
  ExecuteActionAction({
    super.initiator,
    required this.name,
    this.rawInputs,
    this.eventHandlers = const {},
  });

  /// Structured name fields for the contact.
  final String name;
  /// Payload value for raw inputs used by this action.
  final Map<String, dynamic>? rawInputs;
  /// Payload value for event handlers used by this action.
  final Map<String, EnsembleAction?> eventHandlers;

  /// Creates a [ExecuteActionAction] from a YAML or map action payload.
  factory ExecuteActionAction.fromYaml({Invokable? initiator, Map? payload}) {
    if (payload == null) {
      throw LanguageError(
          "${ActionType.executeAction.name} requires a payload with 'name'.");
    }

    final String? name = Utils.optionalString(payload['name']);
    if (name == null || name.isEmpty) {
      throw LanguageError(
          "${ActionType.executeAction.name} requires a non-empty 'name'.");
    }

    final Map<String, dynamic>? inputs =
        Utils.getMap(payload['inputs'])?.cast<String, dynamic>();

    return ExecuteActionAction(
      initiator: initiator,
      name: name,
      rawInputs: inputs,
      eventHandlers: ActionScopeUtil.parseEventHandlers(
          Utils.getMap(payload['events'])),
    );
  }

  /// Runs this action and resolves and runs a reusable action definition.
  @override
  Future<dynamic> execute(BuildContext context, ScopeManager scopeManager) =>
      ActionExecutionInterceptor.current == null
          ? executeDefinition(context, scopeManager)
          : ActionExecutionInterceptor.current!.invokeReusable(
              context,
              ActionExecutionInterceptor.current!.currentScope ?? scopeManager,
              this);

  /// Run a reusable definition with the same input binding and caller handlers.
  /// Hosts may substitute its body without initializing body-owned resources.
  Future<dynamic> executeDefinition(
      BuildContext context, ScopeManager scopeManager,
      {EnsembleAction? replacementBody,
      void Function(String, dynamic)? onInputBound,
      void Function(ScopeManager)? onScopePrepared}) async {
    final Map<String, YamlMap>? actionsMap = scopeManager.pageData.actionsMap;
    if (actionsMap == null || actionsMap.isEmpty) {
      throw LanguageError(
          "No reusable Actions are available in this app. Cannot execute '$name'.");
    }

    final YamlMap? definition = actionsMap[name];
    if (definition == null) {
      throw LanguageError(
          "Reusable Action '$name' is not defined in this app or page.");
    }

    // Extract the parameter list from the reusable Action definition.
    final List<String> parameters = [];
    final dynamic inputsNode = definition['inputs'];
    if (inputsNode is YamlList) {
      for (final dynamic input in inputsNode) {
        if (input != null) {
          parameters.add(input.toString());
        }
      }
    }

    final scopeDefinition = replacementBody == null ? definition : YamlMap();
    final Map<String, YamlMap>? actionApiMap =
        ActionScopeUtil.parseApiMap(scopeDefinition);
    final Map<String, YamlMap?>? apiSnapshot =
        ActionScopeUtil.snapshotPageApisForAction(scopeManager, actionApiMap);
    PreparedActionScope? preparedScope;

    try {
      // Build a child scope with optional Import, API, Global, and input parameters
      final currentScope = ActionScopeUtil.prepareScope(
        parentScope: scopeManager,
        definition: scopeDefinition,
        onInputBound: onInputBound,
        parameters: parameters,
        callInputs: rawInputs ?? const {},
        eventHandlers: eventHandlers,
      );
      preparedScope = currentScope;
      onScopePrepared?.call(currentScope.scope);
      if (replacementBody != null) {
        return await ScreenController().executeActionWithScope(
            context, currentScope.scope, replacementBody);
      }

      // Now resolve and execute the inner Action tree.
      final dynamic bodyNode = definition['body'];
      if (bodyNode == null) {
        throw LanguageError(
            "Action '$name' must define a 'body' payload to run.");
      }

      final EnsembleAction? innerAction =
          EnsembleAction.from(Utils.getYamlMap(bodyNode));
      if (innerAction == null) {
        throw LanguageError(
            "Action '$name' contains an invalid 'body' payload.");
      }

      return await ScreenController()
          .executeActionWithScope(context, currentScope.scope, innerAction);
    } catch (_) {
      // A failed action may never dispatch its terminal event, so do not
      // leave its handlers in the child scope.
      preparedScope?.eventHandlerRegistration?.restore();
      rethrow;
    } finally {
      ActionScopeUtil.restorePageApisAfterAction(scopeManager, apiSnapshot);
    }
  }
}
