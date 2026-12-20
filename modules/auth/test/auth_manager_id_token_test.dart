import 'package:ensemble/framework/stub/auth_context_manager.dart';
import 'package:ensemble_auth/signin/auth_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockFirebaseUser extends Mock implements User {
  _MockFirebaseUser(this.uid, {required this.idToken});

  @override
  final String uid;

  final String? idToken;
  bool getIdTokenCalled = false;
  bool? forceRefresh;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    getIdTokenCalled = true;
    this.forceRefresh = forceRefresh;
    return idToken;
  }
}

void main() {
  test('does not retrieve a token when Firebase UID differs from user ID',
      () async {
    final firebaseUser =
        _MockFirebaseUser('firebase-user-b', idToken: 'current-id-token');
    final user = AuthenticatedUser(id: 'firebase-user-a');

    final idToken = await AuthManager.getIdTokenForUser(user, firebaseUser);

    expect(idToken, isNull);
    expect(firebaseUser.getIdTokenCalled, isFalse);
  });

  test('uses Firebase default token retrieval for the matching user', () async {
    final firebaseUser =
        _MockFirebaseUser('firebase-user-a', idToken: 'current-id-token');
    final user = AuthenticatedUser(id: 'firebase-user-a');

    final idToken = await AuthManager.getIdTokenForUser(user, firebaseUser);

    expect(idToken, 'current-id-token');
    expect(firebaseUser.getIdTokenCalled, isTrue);
    expect(firebaseUser.forceRefresh, isFalse);
  });
}
