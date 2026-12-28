import 'package:ensemble/action/get_network_info_action.dart';
import 'package:ensemble/framework/error_handling.dart';
import 'package:ensemble/framework/stub/location_manager.dart';
import 'package:flutter/foundation.dart';

abstract class NetworkInfoManager {
  Future<LocationPermissionStatus> checkPermission();
  Future<String> getLocationStatus();
  Future<InvokableNetworkInfo> getNetworkInfo();

  /// Whether local network access is allowed, or null if the user hasn't
  /// answered yet or denied it permanently. Never shows a prompt.
  Future<bool?> hasLocalNetworkPermission();

  /// Shows the system prompt if the local network permission is not granted yet.
  Future<LocalNetworkPermissionStatus> requestLocalNetworkPermission();
}

class NetworkInfoManagerStub implements NetworkInfoManager {
  NetworkInfoManagerStub() {}
  @override
  Future<InvokableNetworkInfo> getNetworkInfo() {
    if (kIsWeb) {
      throw ConfigError(
          "NetworkInfo module is not supported on the web. Please review the Ensemble documentation.");
    }
    throw ConfigError(
        "NetworkInfo module is not enabled. Please review the Ensemble documentation.");
  }

  @override
  Future<LocationPermissionStatus> checkPermission() {
    throw ConfigError(
        "NetworkInfo module is not enabled. Please review the Ensemble documentation.");
  }

  @override
  Future<String> getLocationStatus() {
    throw ConfigError(
        "NetworkInfo module is not enabled. Please review the Ensemble documentation.");
  }

  @override
  Future<bool?> hasLocalNetworkPermission() {
    throw ConfigError(
        "NetworkInfo module is not enabled. Please review the Ensemble documentation.");
  }

  @override
  Future<LocalNetworkPermissionStatus> requestLocalNetworkPermission() {
    throw ConfigError(
        "NetworkInfo module is not enabled. Please review the Ensemble documentation.");
  }
}

/// State of Android's local network permission (`ACCESS_LOCAL_NETWORK`).
enum LocalNetworkPermissionStatus {
  granted,

  /// The user said no, but Android will still show the prompt again.
  denied,

  /// Android no longer shows the prompt; only the system settings can change it.
  permanentlyDenied,

  /// The user has not made a choice yet.
  notDetermined,

  /// This platform or OS version doesn't need this Android permission. On iOS
  /// this doesn't mean access is allowed: the system asks on the first local
  /// connection.
  notRequired;

  /// Authorized (true), denied (false) or undecided (null).
  bool? get isAuthorized {
    switch (this) {
      case granted:
      case notRequired:
        return true;
      case denied:
      case permanentlyDenied:
        return false;
      case notDetermined:
        return null;
    }
  }
}
