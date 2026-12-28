package com.ensembleui.ensemble_network_info;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.Build;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/** Checks and requests Android 17's local network permission. */
public class EnsembleNetworkInfoPlugin
    implements FlutterPlugin,
        ActivityAware,
        MethodChannel.MethodCallHandler,
        PluginRegistry.RequestPermissionsResultListener {

  private static final String CHANNEL =
      "com.ensembleui.ensemble_network_info/local_network_permission";

  // Literals instead of SDK constants, so apps can compile against an SDK below 37.
  private static final String PERMISSION = "android.permission.ACCESS_LOCAL_NETWORK";
  private static final int ENFORCED_SDK = 37;

  private static final int REQUEST_CODE = 28737;

  // Android doesn't expose "permanently denied", so a past denial is remembered. Only used to
  // interpret a request's result: it can be outdated after a restored backup or permission reset.
  private static final String PREFS = "ensemble_local_network_permission";
  private static final String KEY_DENIED = "denied";

  private MethodChannel channel;
  private Context context;
  private ActivityPluginBinding activityBinding;

  /** Callers waiting for the prompt; simultaneous requests share one prompt. */
  private final List<MethodChannel.Result> pendingResults = new ArrayList<>();

  private boolean rationaleBeforeRequest;

  @Override
  public void onAttachedToEngine(FlutterPluginBinding binding) {
    context = binding.getApplicationContext();
    channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
    channel.setMethodCallHandler(this);
  }

  @Override
  public void onDetachedFromEngine(FlutterPluginBinding binding) {
    channel.setMethodCallHandler(null);
    channel = null;
    context = null;
  }

  @Override
  public void onMethodCall(MethodCall call, MethodChannel.Result result) {
    switch (call.method) {
      case "check":
        check(result);
        break;
      case "request":
        request(result);
        break;
      default:
        result.notImplemented();
    }
  }

  private void check(MethodChannel.Result result) {
    if (!isEnforced()) {
      result.success("notRequired");
    } else if (isGranted()) {
      result.success(onGranted());
    } else if (!isDeclared()) {
      failNotDeclared(result);
    } else {
      result.success(statusWithoutRequest());
    }
  }

  private String statusWithoutRequest() {
    return shouldShowRationale() ? "denied" : "notDetermined";
  }

  private void request(MethodChannel.Result result) {
    if (!isEnforced()) {
      result.success("notRequired");
    } else if (isGranted()) {
      result.success(onGranted());
    } else if (!isDeclared()) {
      failNotDeclared(result);
    } else if (activityBinding == null) {
      result.error("no_activity", "The permission can only be requested from a visible app.", null);
    } else {
      pendingResults.add(result);
      if (pendingResults.size() == 1) {
        rationaleBeforeRequest = shouldShowRationale();
        activityBinding
            .getActivity()
            .requestPermissions(new String[] {PERMISSION}, REQUEST_CODE);
      }
    }
  }

  @Override
  public boolean onRequestPermissionsResult(
      int requestCode, String[] permissions, int[] grantResults) {
    if (requestCode != REQUEST_CODE) {
      return false;
    }
    String status;
    if (isGranted()) {
      status = onGranted();
    } else if (grantResults.length == 0) {
      // Interrupted, e.g. another permission prompt was already open: nothing was answered.
      status = statusWithoutRequest();
    } else {
      status = onDenied();
    }
    for (MethodChannel.Result result : takePendingResults()) {
      result.success(status);
    }
    return true;
  }

  private String onGranted() {
    if (prefs().contains(KEY_DENIED)) {
      prefs().edit().clear().apply();
    }
    return "granted";
  }

  /**
   * Android only says whether a rationale should be shown: false before the first answer, true
   * after one denial, and false again once it stops prompting. A request that ends in false is
   * therefore permanent only if the user denied before or no prompt was shown (denying another
   * "Nearby devices" permission, e.g. Bluetooth, counts too); otherwise the prompt was dismissed.
   */
  private String onDenied() {
    boolean canAskAgain = shouldShowRationale();
    boolean deniedBefore = rationaleBeforeRequest || prefs().getBoolean(KEY_DENIED, false);
    // The answer to a prompt arrives before the app regains focus.
    boolean promptShown =
        activityBinding == null || !activityBinding.getActivity().hasWindowFocus();
    if (!canAskAgain && !deniedBefore && promptShown) {
      return "notDetermined";
    }
    prefs().edit().putBoolean(KEY_DENIED, true).apply();
    return canAskAgain ? "denied" : "permanentlyDenied";
  }

  /**
   * Declaring the permission is enough for Android 17 to enforce it, even for apps targeting a
   * lower SDK. When such apps don't declare it, Android adds and grants it itself.
   */
  private boolean isEnforced() {
    return Build.VERSION.SDK_INT >= ENFORCED_SDK
        && (context.getApplicationInfo().targetSdkVersion >= ENFORCED_SDK || isDeclared());
  }

  private boolean isGranted() {
    return context.checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED;
  }

  private boolean isDeclared() {
    try {
      PackageInfo info =
          context
              .getPackageManager()
              .getPackageInfo(context.getPackageName(), PackageManager.GET_PERMISSIONS);
      return info.requestedPermissions != null
          && Arrays.asList(info.requestedPermissions).contains(PERMISSION);
    } catch (PackageManager.NameNotFoundException e) {
      return false;
    }
  }

  private void failNotDeclared(MethodChannel.Result result) {
    result.error("not_declared", "Add " + PERMISSION + " to the app's AndroidManifest.xml.", null);
  }

  private boolean shouldShowRationale() {
    Activity activity = activityBinding == null ? null : activityBinding.getActivity();
    return activity != null && activity.shouldShowRequestPermissionRationale(PERMISSION);
  }

  private SharedPreferences prefs() {
    return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
  }

  private List<MethodChannel.Result> takePendingResults() {
    List<MethodChannel.Result> results = new ArrayList<>(pendingResults);
    pendingResults.clear();
    return results;
  }

  @Override
  public void onAttachedToActivity(ActivityPluginBinding binding) {
    activityBinding = binding;
    binding.addRequestPermissionsResultListener(this);
  }

  @Override
  public void onReattachedToActivityForConfigChanges(ActivityPluginBinding binding) {
    onAttachedToActivity(binding);
  }

  @Override
  public void onDetachedFromActivityForConfigChanges() {
    // Keep pending results: Android delivers the answer to the recreated activity.
    detachFromActivity();
  }

  @Override
  public void onDetachedFromActivity() {
    detachFromActivity();
    for (MethodChannel.Result result : takePendingResults()) {
      result.error("no_activity", "The app was closed before the permission was answered.", null);
    }
  }

  private void detachFromActivity() {
    if (activityBinding != null) {
      activityBinding.removeRequestPermissionsResultListener(this);
      activityBinding = null;
    }
  }
}
