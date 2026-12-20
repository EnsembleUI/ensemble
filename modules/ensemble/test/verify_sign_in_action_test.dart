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
  _FakeAuthContextManager(this.users,
      {this.idToken, this.tokenError, this.firebaseUid = 'firebase-user'});

  final List<SignedInUserSnapshot?> users;
  final String? idToken;
  final Object? tokenError;
  final String firebaseUid;
  final String firebaseAppIdentity = 'sports-app:sports-app-id:sports-project';

  @override
  Future<AuthenticatedUser?> getSignedInUser() async =>
      (await getSignedInUserSnapshot())?.user;

  @override
  Future<SignedInUserSnapshot?> getSignedInUserSnapshot() async =>
      users.removeAt(0);

  @override
  Future<String?> getSignedInIdToken(SignedInUserSnapshot user) async {
    if (tokenError != null) throw tokenError!;
    return user.firebaseUid == firebaseUid &&
            user.firebaseAppIdentity == firebaseAppIdentity
        ? idToken
        : null;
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

SignedInUserSnapshot _firebaseUser(String id,
        {String? firebaseUid,
        String firebaseAppIdentity =
            'sports-app:sports-app-id:sports-project'}) =>
    SignedInUserSnapshot(
      user: AuthenticatedUser(id: id, provider: SignInProvider.firebase),
      firebaseUid: firebaseUid ?? id,
      firebaseAppIdentity: firebaseAppIdentity,
    );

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
  testWidgets('drops token when the verified user changes before dispatch',
      (tester) async {
    final authContext = _FakeAuthContextManager([
      _firebaseUser('google-account-a', firebaseUid: 'firebase-user-a'),
      _firebaseUser('google-account-b', firebaseUid: 'firebase-user-b'),
    ], idToken: 'token-for-first-user', firebaseUid: 'firebase-user-a');
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'google-account-b');
    expect(onSignedIn.receivedEvent?.data['idToken'], isNull);
  });

  testWidgets('does not include a token when the Firebase UID does not match',
      (tester) async {
    final authContext = _FakeAuthContextManager([
      _firebaseUser('google-account', firebaseUid: 'firebase-user'),
      _firebaseUser('google-account', firebaseUid: 'firebase-user'),
    ], idToken: 'token-for-different-user', firebaseUid: 'different-user');
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'google-account');
    expect(onSignedIn.receivedEvent?.data['idToken'], isNull);
  });

  testWidgets('still fires onSignedIn when token retrieval fails',
      (tester) async {
    final authContext = _FakeAuthContextManager([
      _firebaseUser('google-account', firebaseUid: 'firebase-user'),
      _firebaseUser('google-account', firebaseUid: 'firebase-user'),
    ], tokenError: StateError('token refresh failed'));
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'google-account');
    expect(onSignedIn.receivedEvent?.data['idToken'], isNull);
  });

  testWidgets('returns the current profile and its token', (tester) async {
    final authContext = _FakeAuthContextManager([
      _firebaseUser('new-google-account', firebaseUid: 'firebase-user-b'),
      _firebaseUser('new-google-account', firebaseUid: 'firebase-user-b'),
    ], idToken: 'token-for-new-user', firebaseUid: 'firebase-user-b');
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onSignedIn = _RecordingAction();
    await VerifySignInAction(onSignedIn: onSignedIn)
        .execute(context, scopeManager);

    expect(onSignedIn.receivedEvent?.data['user'].id, 'new-google-account');
    expect(onSignedIn.receivedEvent?.data['idToken'], 'token-for-new-user');
  });

  testWidgets(
      'does not fire onNotSignedIn for a signed-in user without callback',
      (tester) async {
    final authContext = _FakeAuthContextManager([
      _firebaseUser('google-account', firebaseUid: 'firebase-user'),
    ]);
    GetIt.instance.registerSingleton<AuthContextManager>(authContext);
    addTearDown(() => GetIt.instance.unregister<AuthContextManager>());

    final (scopeManager, context) = await _pumpScope(tester);
    final onNotSignedIn = _RecordingAction();
    await VerifySignInAction(onNotSignedIn: onNotSignedIn)
        .execute(context, scopeManager);

    expect(onNotSignedIn.receivedEvent, isNull);
  });
}
