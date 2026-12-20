import 'package:ensemble/framework/stub/auth_context_manager.dart';
import 'package:ensemble_auth/signin/auth_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockFirebaseApp extends Mock implements FirebaseApp {
  _MockFirebaseApp(this.options);

  @override
  final FirebaseOptions options;
}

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
  test('does not retrieve a token when Firebase UID differs from snapshot UID',
      () async {
    final firebaseUser =
        _MockFirebaseUser('firebase-user-b', idToken: 'current-id-token');
    final user = AuthenticatedUser(id: 'firebase-user-a');

    final idToken =
        await AuthManager.getIdTokenForFirebaseUid(user.id!, firebaseUser);

    expect(idToken, isNull);
    expect(firebaseUser.getIdTokenCalled, isFalse);
  });

  test('uses Firebase default token retrieval for the matching user', () async {
    final firebaseUser =
        _MockFirebaseUser('firebase-user-a', idToken: 'current-id-token');
    final user = AuthenticatedUser(id: 'firebase-user-a');

    final idToken =
        await AuthManager.getIdTokenForFirebaseUid(user.id!, firebaseUser);

    expect(idToken, 'current-id-token');
    expect(firebaseUser.getIdTokenCalled, isTrue);
    expect(firebaseUser.forceRefresh, isFalse);
  });

  test('selects the app matching current auth options among initialized apps',
      () {
    final hostOptions = FirebaseOptions(
        apiKey: 'host-key',
        appId: 'host-app',
        messagingSenderId: 'sender',
        projectId: 'host-project');
    final sportsOptions = FirebaseOptions(
        apiKey: 'sports-key',
        appId: 'sports-app',
        messagingSenderId: 'sender',
        projectId: 'sports-project');
    final hostApp = _MockFirebaseApp(hostOptions);
    final sportsApp = _MockFirebaseApp(sportsOptions);

    final selectedApp = AuthManager.resolveFirebaseAppForAuth(
      customApp: hostApp,
      configuredOptions: sportsOptions,
      initializedApps: [hostApp, sportsApp],
      defaultApp: hostApp,
    );

    expect(selectedApp, same(sportsApp));
  });

  test('does not use the default app when configured options do not match', () {
    final hostOptions = FirebaseOptions(
        apiKey: 'host-key',
        appId: 'host-app',
        messagingSenderId: 'sender',
        projectId: 'host-project');
    final sportsOptions = FirebaseOptions(
        apiKey: 'sports-key',
        appId: 'sports-app',
        messagingSenderId: 'sender',
        projectId: 'sports-project');
    final hostApp = _MockFirebaseApp(hostOptions);

    final selectedApp = AuthManager.resolveFirebaseAppForAuth(
      customApp: null,
      configuredOptions: sportsOptions,
      initializedApps: [hostApp],
      defaultApp: hostApp,
    );

    expect(selectedApp, isNull);
  });
}
