import 'package:ensemble/framework/stub/auth_context_manager.dart';
import 'package:ensemble_auth/signin/auth_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockFirebaseUser extends Mock implements User {
  _MockFirebaseUser(this.uid);

  @override
  final String uid;

  bool getIdTokenCalled = false;
  bool? forceRefresh;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    getIdTokenCalled = true;
    this.forceRefresh = forceRefresh;
    return 'current-id-token';
  }
}

void main() {
  test('rejects another Firebase user for a direct Firebase sign-in', () async {
    final firebaseUser = _MockFirebaseUser('firebase-user-b');
    final user = AuthenticatedUser(
      id: 'firebase-user-a',
      provider: SignInProvider.firebase,
    );

    final idToken = await AuthManager.getIdTokenForUser(user, firebaseUser);

    expect(idToken, isNull);
    expect(firebaseUser.getIdTokenCalled, isFalse);
  });

  test('keeps social provider IDs and uses the current Firebase token',
      () async {
    final firebaseUser = _MockFirebaseUser('firebase-user-id');
    final user = AuthenticatedUser(
      id: 'google-account-id',
      client: SignInClient.google,
      provider: SignInProvider.firebase,
    );

    final idToken = await AuthManager.getIdTokenForUser(user, firebaseUser);

    expect(idToken, 'current-id-token');
    expect(user.id, 'google-account-id');
    expect(firebaseUser.getIdTokenCalled, isTrue);
    expect(firebaseUser.forceRefresh, isFalse);
  });
}
