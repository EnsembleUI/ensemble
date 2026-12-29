import 'package:ensemble/action/sign_in_out_action.dart';
import 'package:ensemble/framework/action.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/event.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/stub/auth_context_manager.dart';
import 'package:ensemble/framework/view/data_scope_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _FakeAuthContextManager implements AuthContextManager {
  _FakeAuthContextManager({this.user, this.idToken, this.tokenError});

  final AuthenticatedUser? user;
  final String? idToken;
  final Object? tokenError;
  bool tokenRequested = false;

  @override
  Future<AuthenticatedUser?> getSignedInUser() async => user;

  @override
  Future<String?> getSignedInIdToken(AuthenticatedUser user) async {
    tokenRequested = true;
    if (tokenError != null) throw tokenError!;
    return idToken;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) async {}

  @override
  Future<AuthenticatedUser?> validateVerificationCode({
    required String provider,
    required String method,
    required String verificationId,
    required String smsCode,
    required Function(String error) onError,
    required Function(AuthenticatedUser, String idToken) onSuccess,
    required Function(String) onVerificationFailure,
  }) async =>
      null;

  @override
  Future<void> resendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required int resendToken,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) async {}
}

class _RecordingAction extends EnsembleAction {
  EnsembleEvent? receivedEvent;

  @override
  Future execute(BuildContext context, ScopeManager scopeManager) async {
    receivedEvent =
        scopeManager.dataContext.contextMap['event'] as EnsembleEvent;
  }
}

Future<(ScopeManager, BuildContext)> _pumpScope(WidgetTester tester) async {
  late ScopeManager scopeManager;
  late BuildContext actionContext;

  await tester.pumpWidget(MaterialApp(
    home: Builder(builder: (context) {
      scopeManager =
          ScopeManager(DataContext(buildContext: context), PageData());
      return DataScopeWidget(
        scopeManager: scopeManager,
        child: Builder(builder: (context) {
          actionContext = context;
          return const SizedBox();
        }),
      );
    }),
  ));

  return (scopeManager, actionContext);
}

void main() {
  testWidgets('exposes the current ID token and preserves the user ID',
      (tester) async {
    final user = AuthenticatedUser(
        id: 'google-account-id', provider: SignInProvider.firebase);
    final authContext =
        _FakeAuthContextManager(user: user, idToken: 'firebase-id-token');
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'google-account-id');
    expect(onSignedIn.receivedEvent?.data['idToken'], 'firebase-id-token');
    expect(authContext.tokenRequested, isTrue);
  });

  testWidgets('fires onSignedIn without a token when token retrieval fails',
      (tester) async {
    final authContext = _FakeAuthContextManager(
      user: AuthenticatedUser(id: 'signed-in-user'),
      tokenError: StateError('token refresh failed'),
    );
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'signed-in-user');
    expect(onSignedIn.receivedEvent?.data['idToken'], isNull);
  });

  testWidgets(
      'does not fire onNotSignedIn for a signed-in user without callback',
      (tester) async {
    final authContext = _FakeAuthContextManager(
      user: AuthenticatedUser(id: 'signed-in-user'),
    );
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onNotSignedIn = _RecordingAction();
    await VerifySignInAction(onNotSignedIn: onNotSignedIn)
        .execute(context, scopeManager);

    expect(onNotSignedIn.receivedEvent, isNull);
    expect(authContext.tokenRequested, isFalse);
  });

  testWidgets('fires onNotSignedIn when there is no signed-in user',
      (tester) async {
    final authContext = _FakeAuthContextManager();
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onNotSignedIn = _RecordingAction();
    await VerifySignInAction(onNotSignedIn: onNotSignedIn)
        .execute(context, scopeManager);

    expect(onNotSignedIn.receivedEvent, isNotNull);
  });

  testWidgets('only fires onSignedIn when both callbacks are configured',
      (tester) async {
    final authContext = _FakeAuthContextManager(
      user: AuthenticatedUser(id: 'signed-in-user'),
      idToken: 'firebase-id-token',
    );
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    final onNotSignedIn = _RecordingAction();
    await VerifySignInAction(
      onSignedIn: onSignedIn,
      onNotSignedIn: onNotSignedIn,
    ).execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['idToken'], 'firebase-id-token');
    expect(onNotSignedIn.receivedEvent, isNull);
  });
}
