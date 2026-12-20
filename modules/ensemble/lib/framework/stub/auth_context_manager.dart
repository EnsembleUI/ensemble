import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble_ts_interpreter/invokables/invokable.dart';

abstract class AuthContextManager {
  Future<AuthenticatedUser?> getSignedInUser();
  Future<SignedInUserSnapshot?> getSignedInUserSnapshot();
  Future<String?> getSignedInIdToken(SignedInUserSnapshot user);
  Future<void> signOut();

  Future<void> sendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  });

  Future<AuthenticatedUser?> validateVerificationCode({
    required String provider,
    required String method,
    required String verificationId,
    required String smsCode,
    required Function(String error) onError,
    required Function(AuthenticatedUser, String idToken) onSuccess,
    required Function(String) onVerificationFailure,
  });

  Future<void> resendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required int resendToken,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  });
}

class AuthContextManagerStub implements AuthContextManager {
  AuthContextManagerStub() {
    throw RuntimeError('Auth is not enabled.');
  }

  @override
  Future<AuthenticatedUser?> getSignedInUser() {
    throw UnimplementedError();
  }

  @override
  Future<String?> getSignedInIdToken(SignedInUserSnapshot user) {
    throw RuntimeError('Auth is not enabled.');
  }

  @override
  Future<SignedInUserSnapshot?> getSignedInUserSnapshot() {
    throw RuntimeError('Auth is not enabled.');
  }

  @override
  Future<void> signOut() {
    throw UnimplementedError();
  }

  @override
  Future<void> sendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) {
    throw RuntimeError('Auth is not enabled.');
  }

  @override
  Future<AuthenticatedUser?> validateVerificationCode({
    required String provider,
    required String method,
    required String verificationId,
    required String smsCode,
    required Function(String error) onError,
    required Function(AuthenticatedUser, String idToken) onSuccess,
    required Function(String) onVerificationFailure,
  }) {
    throw RuntimeError('Auth is not enabled.');
  }

  @override
  Future<void> resendVerificationCode({
    required String provider,
    required String method,
    required String phoneNumber,
    required int resendToken,
    required Function(String verificationId, int? resendToken) onSuccess,
    required Function(String error) onError,
  }) {
    throw RuntimeError('Auth is not enabled.');
  }
}

/// an abstraction of the currently signed in User over the different
/// Sign-in providers (firebase, auth0, ..) as well as Sign-in clients (google, apple, ...)
class AuthenticatedUser with Invokable {
  AuthenticatedUser(
      {this.client,
      this.provider,
      required this.id,
      this.name,
      this.email,
      this.photo,
      this.data,
      this.phoneNumber,
      this.emailLVerified,
      this.tenantId,
      this.creationTime,
      this.lastSignInTime,
      this.isAnonymous = false});

  final SignInClient? client;
  SignInProvider? provider;

  // basic info provided by the sign in clients
  String? id;
  String? name;
  String? email;
  String? photo;

  // extra info provided if use Firebase
  String? phoneNumber;
  bool? emailLVerified;
  String? tenantId;
  DateTime? creationTime;
  DateTime? lastSignInTime;

  bool isAnonymous;

  // optional server credentials (bearer token, cookies, ....) associated with this user account
  // TODO: move to secure storage
  Map? data;
  void setServerCredentials(Map? credentials) {
    if (credentials != null) {
      (data ??= {}).addAll(credentials);
    }
  }

  @override
  Map<String, Function> getters() {
    return {
      'client': () => client?.name,
      'provider': () => provider?.name,
      'id': () => id,
      'name': () => name,
      'email': () => email,
      'photo': () => photo,
      'data': () => data,
      'phoneNumber': () => phoneNumber,
    };
  }

  @override
  Map<String, Function> methods() {
    return {};
  }

  @override
  Map<String, Function> setters() {
    return {};
  }
}

/// A signed-in user with the Firebase identity verified for this check.
class SignedInUserSnapshot {
  const SignedInUserSnapshot({
    required this.user,
    this.firebaseUid,
    this.firebaseAppIdentity,
  });

  final AuthenticatedUser user;
  final String? firebaseUid;
  final String? firebaseAppIdentity;
}

enum SignInClient { google, apple, microsoft, auth0 }

enum SignInProvider {
  local, // store the login state locally on the client
  server, // login on the server. Client will trigger onAuthenticated but not onSignedIn
  firebase,
  auth0
}
