import 'dart:async';
import 'dart:io';
import 'package:collection/collection.dart';

import 'package:ensemble/action/invoke_api_action.dart';
import 'package:ensemble/ensemble.dart';
import 'package:ensemble/framework/apiproviders/api_provider.dart';
import 'package:ensemble/framework/data_context.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/extensions.dart';
import 'package:ensemble/framework/scope.dart';
import 'package:ensemble/framework/storage_manager.dart';
import 'package:ensemble/framework/stub/auth_context_manager.dart';
import 'package:ensemble/screen_controller.dart';
import 'package:ensemble/util/utils.dart';
import 'package:ensemble_auth/signin/google_auth_manager.dart';
import 'package:ensemble_auth/signin/sign_in_with_verification_code.dart';
import 'package:ensemble_auth/signin/sign_in_with_server_api_action.dart';
import 'package:ensemble_auth/signin/signin_utils.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// This abstract out different method of Sign In (local, custom, Firebase, Auth0, ...)
class AuthManager with UserAuthentication {
  static final AuthManager _instance = AuthManager._internal();

  AuthManager._internal();

  factory AuthManager() {
    return _instance;
  }

  FirebaseApp? customFirebaseApp; // custom Firebase App

  /// Sign in with credentials from providers (e.g. Google, Apple) or via Firebase
  Future<String?> signInWithSocialCredential(BuildContext context,
      {required AuthenticatedUser user,
      required String idToken,
      AuthToken? token,
      /// Optional string but required to complete Firebase Auth Sign-In with Apple flow.
      ///
      /// This is the authorization code returned by Apple Sign In and will be used to authenticate with Firebase as the accessToken.
      ///
      /// Can be `null` since it only applies to Apple Sign In
      /// See [Firebase docs](https://firebase.google.com/docs/auth/ios/apple#sign_in_with_apple_and_authenticate_with_firebase) for more information.
      /// Inspriration from [Mediuam](https://medium.com/@muhammad.fathy/resolving-the-firebase-auth-invalid-credential-invalid-oauth-response-from-apple-com-6bca6b6a8575)
      String? authCode,
      /// Optional string which, if set, will be be embedded in the resulting `identityToken` for Firebase Auth Sign-In with Apple flow.
      ///
      /// This can be used to mitigate replay attacks by using a unique argument per sign-in attempt.
      ///
      /// Can be `null`, in which case no nonce will be passed to the request.
      /// See [Firebase docs](https://firebase.google.com/docs/auth/ios/apple#sign_in_with_apple_and_authenticate_with_firebase) for more information.
      String? rawNonce}) async {
    if (user.provider == null || user.provider == SignInProvider.local) {
      return _signInLocally(context, user: user);
    } else if (user.provider == SignInProvider.firebase) {
      return _signInWithFirebase(context, user: user, idToken: idToken, authCode: authCode, rawNonce: rawNonce);
    }
    // else if (user.provider == SignInProvider.auth0) {
    //   return _updateCurrentUser(context, user);
    // }
    return null;
  }

  /// After authenticated the user, redirect to a Server API with the idToken
  /// to retrieve Server-specific credentials (bearer, cookies,..). Once completed
  /// we sign the user in, and save the credentials to ${auth.user.data}
  Future<String?> signInWithServerCredential(BuildContext context,
      {required AuthenticatedUser user,
      required String idToken,
      required SignInWithServerAPIAction signInAPI}) async {
    Response? response = await InvokeAPIController().executeWithContext(
        context, signInAPI,
        additionalInputs: {'idToken': idToken, 'user': user});
    if (response != null) {
      // eval the server credentials and save to user object
      if (signInAPI.signInCredentials != null) {
        ScopeManager? scopeManager =
            ScreenController().getScopeManager(context);
        if (scopeManager != null) {
          ScopeManager tempScope =
              scopeManager.createChildScope(ephemeral: true);
          tempScope.dataContext
              .addDataContextById('response', APIResponse(response: response));

          Map credentials = {};
          signInAPI.signInCredentials!.forEach((key, value) {
            credentials[key] = tempScope.dataContext.eval(value);
          });
          user.setServerCredentials(credentials);
        }
      }
      return await _signInLocally(context, user: user);
    }
    return null;
  }

  Future<String?> signInAnonymously(
    BuildContext context,
  ) async {
    try {
      customFirebaseApp ??= await _initializeFirebaseSignIn();
      final _auth = FirebaseAuth.instanceFor(app: customFirebaseApp!);

      UserCredential userCredential = await _auth.signInAnonymously();
      User? user = userCredential.user;
      if (user == null) {
        print('Sign in anonymous failed');
        return null;
      }
      String? firebaseToken = await user.getIdToken();

      updateCurrentFirebaseUser(context, user);
      return firebaseToken;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<String?> signInWithCustomToken(
      BuildContext context,
      {required String jwtToken}
  ) async {
    try {
      // Get the ScopeManager to access DataContext
      // and Evaluate jwtToken from ensemble.storage
      ScopeManager? scopeManager = ScreenController().getScopeManager(context);
      String evaluatedJwtToken = jwtToken;
      if (scopeManager != null) {
        evaluatedJwtToken =
            scopeManager.dataContext.eval(jwtToken)?.toString() ?? jwtToken;
      }
      customFirebaseApp ??= await _initializeFirebaseSignIn();
      final _auth = FirebaseAuth.instanceFor(app: customFirebaseApp!);

      UserCredential userCredential = await _signInWithCustomTokenWithRetry(
        _auth,
        evaluatedJwtToken,
      );
      User? user = userCredential.user;
      if (user == null) {
        throw StateError('Firebase sign-in failed. User is null.');
      }
      String? firebaseToken = await user.getIdToken();

      updateCurrentFirebaseUser(context, user);
      return firebaseToken;
    } catch (e) {
      debugPrint('Error during Firebase sign-in: $e');
      rethrow;
    }
  }

  Future<UserCredential> _signInWithCustomTokenWithRetry(
    FirebaseAuth auth,
    String token, {
    int maxAttempts = 4,
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await auth.signInWithCustomToken(token);
      } catch (error) {
        lastError = error;
        if (!_isRetryableFirebaseAuthError(error) || attempt >= maxAttempts) {
          rethrow;
        }
        if (kDebugMode) {
        debugPrint(
            'Retrying Firebase custom-token sign-in after transient error '
            '($attempt/$maxAttempts): $error',
          );
        }
        await Future<void>.delayed(Duration(milliseconds: 300 * attempt));
      }
    }
    throw lastError ?? StateError('Firebase custom-token sign-in failed.');
  }

  bool _isRetryableFirebaseAuthError(Object error) {
    if (error is FirebaseAuthException) {
      return error.code == 'network-request-failed';
    }
    if (error is SocketException || error is TimeoutException) {
      return true;
    }
    final message = error.toString().toLowerCase();
    return message.contains('network-request-failed') ||
        message.contains('connection reset') ||
        message.contains('connection closed') ||
        message.contains('timed out') ||
        message.contains('socketexception');
  }

  Future<void> updateCurrentFirebaseUser(BuildContext context, User newUser) async {
    await StorageManager()
        .writeToSystemStorage(UserAuthentication._idKey, newUser.uid);
    await StorageManager().writeToSystemStorage(
        UserAuthentication._providerKey, SignInProvider.firebase.name);
    await StorageManager()
        .writeToSystemStorage(UserAuthentication._isAnonymous, newUser.isAnonymous);
  }

  Future<String?> _signInLocally(BuildContext context,
      {required AuthenticatedUser user, AuthToken? token}) async {
    // update the current user
    await _updateCurrentUser(context, user);

    // TODO: think this through a bit
    // save the access token to storage. This will become
    // the bearer token to any API with serviceId = AuthProvider.id
    // if (token != null) {
    //   const FlutterSecureStorage().write(
    //       key: "${user.provider}_accessToken", value: token.token);
    // }

    return token?.token;
  }

  Future<String?> _signInWithFirebase(BuildContext context,
      {required AuthenticatedUser user,
      required String idToken,
      AuthToken? token,
      String? authCode,
      String? rawNonce}) async {
    // initialize Firebase once
    customFirebaseApp ??= await _initializeFirebaseSignIn();

    final credential = _formatCredential(
        client: user.client, idToken: idToken, accessToken: token?.token, authCode: authCode, rawNonce: rawNonce);
    final UserCredential authResult =
        await FirebaseAuth.instanceFor(app: customFirebaseApp!)
            .signInWithCredential(credential);
    final User? firebaseUser = authResult.user;
    if (firebaseUser == null) {
      throw RuntimeError('Unable to Sign In');
    }

    _enrichUserFromFirebase(user: user, firebaseInfo: firebaseUser);
    await _updateCurrentUser(context, user);
    return await firebaseUser.getIdToken();
  }

  OAuthCredential _formatCredential(
      {SignInClient? client, required String idToken, String? accessToken, String? authCode, String? rawNonce}) {
    if (client == SignInClient.google) {
      return GoogleAuthProvider.credential(
          idToken: idToken, accessToken: accessToken);
    } else if (client == SignInClient.apple) {
      /// Supply rawNonce and authCode as the accessToken to complete the  Apple Sign In Flow
      return OAuthProvider('apple.com').credential(idToken: idToken, rawNonce: rawNonce, accessToken: authCode);
    }
    throw RuntimeError("Invalid Sign In Client");
  }

  FirebaseOptions? _firebaseOptionsForCurrentPlatform() {
    final config = Ensemble().getAccount()?.firebaseConfig;
    // Same order as Firestore: phone browsers report iOS/Android as
    // defaultTargetPlatform even when kIsWeb is true, and accounts.firebase
    // often has those blocks without a web block.
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return config?.iOSConfig;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return config?.androidConfig;
    }
    if (kIsWeb) {
      return config?.webConfig;
    }
    return null;
  }

  bool _hasInitializedFirebaseApp() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseApp? _matchingInitializedApp(FirebaseOptions options) {
    return Firebase.apps.firstWhereOrNull((app) {
      try {
        return SignInUtils.areFirebaseOptionsEqual(app.options, options);
      } catch (_) {
        return false;
      }
    });
  }

  FirebaseApp _preferredInitializedApp() {
    try {
      return Firebase.app();
    } catch (_) {
      return Firebase.apps.first;
    }
  }

  Future<FirebaseApp> _initializeFirebaseSignIn() async {
    final options = _firebaseOptionsForCurrentPlatform();
    final matchingApp =
        options == null ? null : _matchingInitializedApp(options);
    // The Ensemble studio id is only needed as a name when we have to create
    // a second FirebaseApp. Native startup and Firestore may already have one.
    final String? ensembleAppId = options != null && matchingApp == null
        ? await SignInUtils.getAppIdFromYaml()
        : null;

    final plan = SignInUtils.planFirebaseSignIn(
      hasPlatformOptions: options != null,
      hasMatchingInitializedApp: matchingApp != null,
      hasAnyInitializedApp: _hasInitializedFirebaseApp(),
      ensembleAppId: ensembleAppId,
    );

    switch (plan) {
      case FirebaseSignInPlan.useExistingApp:
        return matchingApp ?? _preferredInitializedApp();
      case FirebaseSignInPlan.createNamedApp:
        return Firebase.initializeApp(
          name: ensembleAppId!,
          options: options!,
        );
      case FirebaseSignInPlan.notConfigured:
        throw ConfigError('Firebase is not configured for this platform.');
    }
  }

  /// enrich the passed in User with information from Firebase
  void _enrichUserFromFirebase(
      {required AuthenticatedUser user, required User firebaseInfo}) {
    // update basic info if not already there
    user.name ??= firebaseInfo.displayName;
    user.email ??= firebaseInfo.email;
    user.photo ??= firebaseInfo.photoURL;

    // update new info from Firebase
    user.phoneNumber = firebaseInfo.phoneNumber;
    user.emailLVerified = firebaseInfo.emailVerified;
    user.tenantId = firebaseInfo.tenantId;
    user.creationTime = firebaseInfo.metadata.creationTime;
    user.lastSignInTime = firebaseInfo.metadata.lastSignInTime;
  }

  Future<void> signOut(BuildContext context) async {
    AuthenticatedUser? user = getCurrentUser();
    if (user != null) {
      // sign out with the Sign In Providers first
      if (user.provider == SignInProvider.firebase) {
        if (customFirebaseApp != null) {
          await FirebaseAuth.instanceFor(app: customFirebaseApp!).signOut();
        }
        // } else if (user.provider == SignInProvider.auth0) {
        //   await Auth0CredentialsManager().signOut();
      } else {
        // If we don't use the provider, sign out with the signIn clients
        if (user.client == SignInClient.google) {
          // TODO: save the instance of recreate the Google Sign In
          //await GoogleSignIn().signOut();
        } else if (user.client == SignInClient.apple) {
          // there is no sign out for Apple
        } else if (user.client == SignInClient.microsoft) {}
      }

      // then remove user from storage
      await _clearCurrentUser(context);
    }
  }

  /// check if the user is current signed in or not.
  Future<bool> isSignedIn() {
    return getSignedInUser().then((user) => user != null);
  }

  Future<AuthenticatedUser?> getSignedInUser() async {
    return (await getSignedInUserSnapshot())?.user;
  }

  Future<SignedInUserSnapshot?> getSignedInUserSnapshot() async {
    AuthenticatedUser? user = getCurrentUser();
    if (user == null) {
      return null;
    }

    // Storage can outlive the Firebase session — confirm Auth still has a user.
    if (user.provider == SignInProvider.firebase ||
        (user.provider == null && user.client == null)) {
      final app = _firebaseAppForCurrentAuth();
      if (app == null) {
        return null;
      }
      final firebaseUser = FirebaseAuth.instanceFor(app: app).currentUser;
      if (firebaseUser == null) return null;
      if (user.client == SignInClient.google) {
        user = await _getSignedInUserFromGoogle(user.provider);
        if (user == null) {
          return null;
        }
      }
      return SignedInUserSnapshot(
        user: user,
        firebaseUid: firebaseUser.uid,
        firebaseAppIdentity: _firebaseAppIdentity(app),
      );
    }

    if (user.client == SignInClient.google) {
      user = await _getSignedInUserFromGoogle(user.provider);
    }
    return user == null ? null : SignedInUserSnapshot(user: user);
  }

  Future<String?> getSignedInIdToken(SignedInUserSnapshot signedInUser) async {
    final expectedFirebaseUid = signedInUser.firebaseUid;
    if (expectedFirebaseUid == null) {
      return null;
    }

    final app = _firebaseAppForCurrentAuth();
    if (app == null ||
        _firebaseAppIdentity(app) != signedInUser.firebaseAppIdentity) {
      return null;
    }
    final firebaseUser = FirebaseAuth.instanceFor(app: app).currentUser;
    return getIdTokenForFirebaseUid(expectedFirebaseUid, firebaseUser);
  }

  String _firebaseAppIdentity(FirebaseApp app) =>
      '${app.name}:${app.options.appId}:${app.options.projectId}';

  @visibleForTesting
  static Future<String?> getIdTokenForFirebaseUid(
      String expectedFirebaseUid, User? firebaseUser) {
    if (firebaseUser == null || firebaseUser.uid != expectedFirebaseUid) {
      return Future.value(null);
    }
    return firebaseUser.getIdToken();
  }

  FirebaseApp? _firebaseAppForCurrentAuth() {
    if (customFirebaseApp != null) {
      final options = _firebaseOptionsForCurrentPlatform();
      if (options == null ||
          SignInUtils.areFirebaseOptionsEqual(
              customFirebaseApp!.options, options)) {
        return customFirebaseApp;
      }
    }

    List<FirebaseApp> initializedApps;
    try {
      initializedApps = Firebase.apps;
    } catch (_) {
      initializedApps = const [];
    }

    final options = _firebaseOptionsForCurrentPlatform();
    FirebaseApp? defaultApp;
    if (options == null) {
      try {
        defaultApp = Firebase.app();
      } catch (_) {
        // Without configured options, only the default app can be selected safely.
      }
    }

    return resolveFirebaseAppForAuth(
      customApp: null,
      configuredOptions: options,
      initializedApps: initializedApps,
      defaultApp: defaultApp,
    );
  }

  @visibleForTesting
  static FirebaseApp? resolveFirebaseAppForAuth({
    required FirebaseApp? customApp,
    required FirebaseOptions? configuredOptions,
    required List<FirebaseApp> initializedApps,
    FirebaseApp? defaultApp,
  }) {
    if (customApp != null &&
        (configuredOptions == null ||
            SignInUtils.areFirebaseOptionsEqual(
                customApp.options, configuredOptions))) {
      return customApp;
    }

    if (configuredOptions != null) {
      return initializedApps.firstWhereOrNull((app) {
        try {
          return SignInUtils.areFirebaseOptionsEqual(
              app.options, configuredOptions);
        } catch (_) {
          return false;
        }
      });
    }

    return defaultApp;
  }

  Future<AuthenticatedUser?> _getSignedInUserFromGoogle(
      SignInProvider? provider) async {
    var account = await GoogleAuthManager().getSignedInUser();
    return account != null
        ? SignInUtils.fromGoogleUser(account, provider: provider)
        : null;
  }
}

mixin UserAuthentication {
  static const _clientKey = 'user.client';
  static const _providerKey = 'user.provider';
  static const _idKey = 'user.id';
  static const _nameKey = 'user.name';
  static const _emailKey = 'user.email';
  static const _photoKey = 'user.photo';
  static const _dataKey = 'user.data';

  static const _phoneNumberKey = 'user.phonenumber';
  static const _emailVerifiedKey = 'user.emailverified';
  static const _tenantIdKey = 'user.tenantId';
  static const _creationTimeKey = 'user.creationTime';
  static const _lastSignInTimeKey = 'user.lastSignInTime';
  static const _isAnonymous = 'user.isAnonymous';

  bool hasCurrentUser() => StorageManager().hasDataFromSystemStorage(_idKey);

  AuthenticatedUser? getCurrentUser() {
    if (hasCurrentUser()) {
      return AuthenticatedUser(
        client: SignInClient.values
            .from(StorageManager().readFromSystemStorage(_clientKey)),
        provider: SignInProvider.values
            .from(StorageManager().readFromSystemStorage(_providerKey)),
        id: StorageManager().readFromSystemStorage(_idKey),
        name: StorageManager().readFromSystemStorage(_nameKey),
        email: StorageManager().readFromSystemStorage(_emailKey),
        photo: StorageManager().readFromSystemStorage(_photoKey),
        data: StorageManager().readFromSystemStorage(_dataKey),
        phoneNumber: StorageManager().readFromSystemStorage(_phoneNumberKey),
        emailLVerified:
            StorageManager().readFromSystemStorage(_emailVerifiedKey),
        tenantId: StorageManager().readFromSystemStorage(_tenantIdKey),
        creationTime: StorageManager().readFromSystemStorage(_creationTimeKey),
        lastSignInTime:
            StorageManager().readFromSystemStorage(_lastSignInTimeKey),
        isAnonymous:
            StorageManager().readFromSystemStorage(_isAnonymous) ?? false,
      );
    }
    return null;
  }

  /// Replace the existing User with a brand new User.
  /// We try to minimize events dispatchers.
  /// TODO: refactor this to dispatch a single User object
  Future<void> _updateCurrentUser(
      BuildContext context, AuthenticatedUser newUser) async {
    await StorageManager().writeToSystemStorage(_idKey, newUser.id);
    await StorageManager()
        .writeToSystemStorage(_clientKey, newUser.client?.name);
    await StorageManager()
        .writeToSystemStorage(_providerKey, newUser.provider?.name);

    if (newUser.name != null) {
      await StorageManager().writeToSystemStorage(_nameKey, newUser.name);
      _dispatchUserField(context, 'name', newUser.name);
    } else {
      await StorageManager().removeFromSystemStorage(_nameKey);
      _dispatchUserField(context, 'name', null);
    }

    if (newUser.email != null) {
      await StorageManager().writeToSystemStorage(_emailKey, newUser.email);
      _dispatchUserField(context, 'email', newUser.email);
    } else {
      await StorageManager().removeFromSystemStorage(_emailKey);
      _dispatchUserField(context, 'email', null);
    }

    if (newUser.photo != null) {
      await StorageManager().writeToSystemStorage(_photoKey, newUser.photo);
      _dispatchUserField(context, 'photo', newUser.photo);
    } else {
      await StorageManager().removeFromSystemStorage(_photoKey);
      _dispatchUserField(context, 'photo', null);
    }

    if (newUser.data != null) {
      await StorageManager().writeToSystemStorage(_dataKey, newUser.data);
      _dispatchUserField(context, 'data', newUser.data);
    } else {
      await StorageManager().removeFromSystemStorage(_dataKey);
      _dispatchUserField(context, 'data', null);
    }
  }

  Future<void> _clearCurrentUser(BuildContext context) async {
    await StorageManager().removeFromSystemStorage(_idKey);
    await StorageManager().removeFromSystemStorage(_clientKey);
    await StorageManager().removeFromSystemStorage(_providerKey);

    await StorageManager().removeFromSystemStorage(_nameKey);
    _dispatchUserField(context, 'name', null);

    await StorageManager().removeFromSystemStorage(_emailKey);
    _dispatchUserField(context, 'email', null);

    await StorageManager().removeFromSystemStorage(_photoKey);
    _dispatchUserField(context, 'photo', null);

    await StorageManager().removeFromSystemStorage(_dataKey);
    _dispatchUserField(context, 'data', null);
  }

  void _dispatchUserField(BuildContext context, String key, dynamic value) {
    ScreenController().dispatchSystemStorageChanges(context, key, value,
        storagePrefix: 'user');
  }
}

/// publicly exposed as Context
class AuthContextManagerImpl with Invokable implements AuthContextManager {
  @override
  Map<String, Function> getters() {
    return {
      'user': () => AuthManager().getCurrentUser(),
    };
  }

  @override
  Map<String, Function> methods() {
    return {
      // 'isSignedIn': () => AuthManager().isSignedIn(),
      'signIn': _processSignInFromServer,
      'signOut': () => signOut(),
    };
  }

  // this SignIn is using a Server SignInProvider
  void _processSignInFromServer(dynamic inputs) {
    // TODO Think this through, this is doing the Sign in on the server-side.
    // Server should be sending back:
    // 1. a token that we can append to every server call to tell the server
    // who this person is
    // 2. Basic user information so we can display and bind to. (technically
    // we don't need any but it'll be more consistent with other providers)
  }

  @override
  Map<String, Function> setters() {
    return {};
  }

  /// this method is exposed to the main module
  @override
  Future<AuthenticatedUser?> getSignedInUser() {
    return AuthManager().getSignedInUser();
  }

  @override
  Future<SignedInUserSnapshot?> getSignedInUserSnapshot() {
    return AuthManager().getSignedInUserSnapshot();
  }

  @override
  Future<String?> getSignedInIdToken(SignedInUserSnapshot user) {
    return AuthManager().getSignedInIdToken(user);
  }

  /// this method is exposed to the main module
  @override
  Future<void> signOut() {
    return AuthManager().signOut(Utils.globalAppKey.currentContext!);
  }

  /// Sends a phone verification code to the given phone number.
  @override
  Future<void> sendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final SignInWithVerificationCode _signInWithVerificationCode =
          SignInWithVerificationCode();
      await _signInWithVerificationCode.sendVerificationCode(
        provider: provider,
        method: method,
        phoneNumber: phoneNumber,
        onSuccess: (verificationId, resendToken) {
          onSuccess(verificationId, resendToken);
        },
        onError: (e) {
          onError(e.message ?? 'An error occurred while sending code');
        },
      );
    } catch (e) {
      onError('Unexpected error occurred: $e');
    }
  }

  /// Verifies a phone code using [smsCode] and [verificationId].
  @override
  Future<AuthenticatedUser?> validateVerificationCode({
    required String provider,
    required String method,
    required String smsCode,
    required String verificationId,
    required Function(AuthenticatedUser, String idToken) onSuccess,
    required Function(String) onError,
    required Function(String) onVerificationFailure,
  }) async {
    try {
      final SignInWithVerificationCode _signInWithVerificationCode =
          SignInWithVerificationCode();
      final response =
          await _signInWithVerificationCode.validateVerificationCode(
        provider: provider,
        method: method,
        smsCode: smsCode,
        verificationId: verificationId,
      );

      if (response != null) {
        final user = response['user'];
        final idToken = response['idToken'];

        await AuthManager()._updateCurrentUser(
          Utils.globalAppKey.currentContext!,
          user,
        );

        onSuccess(user, idToken);
      } else {
        onError('Something went wrong, User not found');
      }

      return response?['user'];
    } catch (e) {
      onVerificationFailure('Error verifying phone code: ${e.toString()}');
      return null;
    }
  }

  /// Resends the verification code using [resendToken].
  @override
  Future<void> resendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required int resendToken,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) {
    final SignInWithVerificationCode _signInWithVerificationCode =
        SignInWithVerificationCode();
    return _signInWithVerificationCode.resendVerificationCode(
      provider: provider,
      method: method,
      phoneNumber: phoneNumber,
      resendToken: resendToken,
      onSuccess: (verificationId, newResendToken) {
        onSuccess(verificationId, newResendToken);
      },
      onError: (e) {
        onError('Error resending phone verification: ${e.message}');
      },
    );
  }
}

class AuthToken {
  AuthToken({required this.tokenType, required this.token});

  TokenType tokenType;
  String token;
}

enum TokenType {
  token, // Authorization: <token>
  bearerToken // Authorization: Bearer <token>
}
