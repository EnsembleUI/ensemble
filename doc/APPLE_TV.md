# Apple TV (tvOS)

How to build an Ensemble app for Apple TV from the starter, and which plugins work there.

Apple TV builds use [flutter-tvos](https://github.com/fluttertv/flutter-tvos), a Flutter fork with tvOS support. Its command is `flutter-tvos` instead of `flutter`. Plugins need a separate Apple TV version (`<plugin>_tvos`, published by [fluttertv.dev](https://pub.dev/publishers/fluttertv.dev/packages)). Ensemble itself already handles Apple TV (for example, it skips Workmanager there), so the app needs only the Apple TV plugins and the `tvos/` project.

## 1. Requirements

These are the versions the starter is tested with.

| What         | Version                                                                                            |
| ------------ | -------------------------------------------------------------------------------------------------- |
| macOS        | Apple silicon                                                                                      |
| Xcode        | 27, with the tvOS platform installed (Xcode → Settings → Components)                               |
| flutter-tvos | `v3.47.7-tvos.1.11.3` (Flutter 3.47.7, Dart 3.13.5)                                                |
| CocoaPods    | 1.17. Flutter comes through Swift Package Manager; plugins without a Swift package still use pods. |
| Apple TV     | Apple TV 4K simulator with tvOS 27. The `tvos/` project's deployment target is tvOS 15.0.          |

## 2. Install flutter-tvos

Check out this exact tag; other versions are untested:

```bash
git clone https://github.com/fluttertv/flutter-tvos.git ~/Development/flutter-tvos
cd ~/Development/flutter-tvos
git checkout v3.47.7-tvos.1.11.3
export PATH="$PATH:$HOME/Development/flutter-tvos/bin"   # add to ~/.zshrc
flutter-tvos precache
flutter-tvos doctor
```

Don't use `flutter-tvos upgrade`; it moves to the newest release.

## 3. Make the starter Apple TV ready

1. Enable the modules your app needs first (`npm run hasAuth`, `npm run hasRemoteConfig`, …).
2. Run:

   ```bash
   cd starter
   npm run hasAppleTV        # or: dart run scripts/enable_tvos.dart
   flutter-tvos pub get
   ```

`hasAppleTV` turns on the Apple TV block in `pubspec.yaml`:

- Lines marked `# [tvos]` are the Apple TV plugins Ensemble itself needs. They are always turned on.
- Lines marked `# [tvos:<module>]` are turned on only when that module is enabled. Run `npm run hasAppleTV` again after enabling more modules; it only adds what's missing.

To turn them off again (modules stay enabled):

```bash
npm run hasAppleTV disable=true
flutter pub get
```

The `tvos/` project is already in the starter: bundle ID `com.ensembleui.starter.tvos`, display name "Starter". Change the bundle ID to your own before you publish.

### Why the Apple TV plugins are in the starter, not in Ensemble

We tested this: flutter-tvos also picks up an Apple TV plugin that comes from Ensemble's own `pubspec.yaml`. We still keep them in the starter, turned off by default:

- **Most Ensemble apps are not Apple TV apps.** Putting the plugins in Ensemble would add them to every Android, iOS and web app.
- **They would hold back Ensemble's upgrades.** Each Apple TV plugin only works with certain versions of the normal plugin. If one falls behind, Ensemble couldn't upgrade that plugin (Firebase, for example) for anyone. This already happens with `device_info_plus_tvos` and `package_info_plus_tvos` (see §9). In the starter, a conflict like that only affects Apple TV apps, and the fix is removing one line.
- **They need a newer Dart.** The Apple TV plugins need Dart 3.10 or newer. Ensemble still supports older Flutter versions (CI builds the starter with Flutter 3.27.2).
- **Many plugins have no Apple TV version yet** (§9). Ensemble can't depend on Apple TV support it doesn't have; the app decides which features it uses on Apple TV.

This is the same idea as the starter's modules: what an app doesn't use stays out.

## 4. Run on the simulator

```bash
xcrun simctl list devices available | grep -i "apple tv"
xcrun simctl boot "<simulator id>"
open -a Simulator

flutter-tvos run -d <simulator id>
```

## 5. Run on a real Apple TV

1. Pair the Apple TV with Xcode: on the Apple TV, open Settings → Remotes and Devices → Remote App and Devices; in Xcode, open Window → Devices and Simulators.
2. Open `tvos/Runner.xcworkspace` and choose your team under Runner target → Signing & Capabilities.
3. Run a **release** build. A debug build waits for a debugger that never attaches over the network, so the screen stays black.

```bash
flutter-tvos devices    # use the id it shows
flutter-tvos run --release -d <device id>
```

## 6. Build for TestFlight

1. Set your team, bundle ID and signing in Xcode (Runner target → Signing & Capabilities).
2. Build:

   ```bash
   flutter-tvos build tvos --release --no-tree-shake-icons --build-name 1.0 --build-number <n>
   ```

   `--no-tree-shake-icons` is needed because Ensemble creates `IconData` at runtime, the same as for the other platforms.

3. In Xcode, open `tvos/Runner.xcworkspace`, choose **Any tvOS Device (arm64)**, then **Product → Archive** and **Distribute App → App Store Connect**. flutter-tvos has no `build ipa`.

## 7. Firebase

Apple TV builds use the iOS Firebase values (the `ios_*` values of the module commands, `accounts.firebase.ios` in `ensemble-config.yaml`), the same way Android TV uses the Android values. For an app that is only on Apple TV, put the Apple TV app's values there.

Tested on the Apple TV 4K simulator (tvOS 27) with a real Firebase project, through the starter's own start-up code:

| Product         | Result                                                                                                   |
| --------------- | -------------------------------------------------------------------------------------------------------- |
| Core            | Works: the starter's generated start-up creates the default app                                          |
| Analytics       | Works: `logEvent`                                                                                         |
| Crashlytics     | Works: non-fatal error recorded                                                                           |
| Remote Config   | Works: `fetchAndActivate` returned the project's values                                                   |
| Auth            | Reaches Firebase (the test project has anonymous sign-in turned off)                                      |
| Firestore       | Reaches Firebase (the test project's rules deny the read)                                                 |
| Functions       | Reaches Firebase (called a function that doesn't exist: `not-found`)                                      |
| Messaging       | Plugin works; no FCM token on the simulator because it has no APNs token. Apple TV shows a notification permission prompt for badges only. |
| App Check       | Reaches Firebase (debug provider; the debug token wasn't registered in the test project)                  |

The full starter app also runs with the Remote Config, Analytics, Auth and notification modules enabled.

## 8. Screen size

Apple TV gives Flutter a 1920×1080 screen; Android TV gives it 960×540. So the same screens look half as big on Apple TV.

The environment variable `APPLE_TV_ANDROID_TV_SIZE` fixes that. When it is `true`, Ensemble lays the app out at half the screen size (960×540 on a 1080p Apple TV) and scales it up exactly 2×, so the app looks the same as on Android TV and text stays sharp. Dialogs and pushed screens are scaled too. It has no effect on other platforms.

The starter turns it on in `ensemble/ensemble-config.yaml`:

```yaml
environmentVariables:
  APPLE_TV_ANDROID_TV_SIZE: true
```

It can also be set in `ensemble/.env.config` (`APPLE_TV_ANDROID_TV_SIZE=true`) or as an environment variable of the app in Ensemble Studio; the local files win over Studio. Missing or any other value means off: Ensemble then uses Apple TV's own 1920×1080 size. Apps that embed Ensemble and already scale their Apple TV UI should leave it off.

## 9. Plugin support

### Apple TV versions in the starter

| Plugin                                   | Apple TV package                           | Used by                       |
| ---------------------------------------- | ------------------------------------------ | ----------------------------- |
| shared_preferences                       | `shared_preferences_tvos`                  | Ensemble                      |
| path_provider                            | `path_provider_tvos`                       | Ensemble                      |
| flutter_secure_storage                   | `flutter_secure_storage_tvos`              | Ensemble                      |
| sqflite                                  | `sqflite_tvos`                             | Ensemble                      |
| connectivity_plus                        | `connectivity_plus_tvos`                   | Ensemble                      |
| url_launcher                             | `url_launcher_tvos`                        | Ensemble                      |
| wakelock_plus                            | `wakelock_plus_tvos`                       | Ensemble                      |
| video_player                             | `video_player_tvos`                        | Ensemble                      |
| audioplayers                             | `audioplayers_tvos`                        | Ensemble                      |
| firebase_core                            | `firebase_core_tvos`                       | Ensemble                      |
| cloud_firestore                          | `cloud_firestore_tvos`                     | Ensemble                      |
| cloud_functions                          | `cloud_functions_tvos`                     | Ensemble                      |
| firebase_messaging                       | `firebase_messaging_tvos`                  | Ensemble                      |
| firebase_app_check                       | `firebase_app_check_tvos`                  | Ensemble                      |
| firebase_analytics, firebase_crashlytics | `…_tvos`                                   | `ensemble_firebase_analytics` |
| firebase_remote_config                   | `firebase_remote_config_tvos`              | `ensemble_remote_config`      |
| firebase_auth                            | `firebase_auth_tvos`                       | `ensemble_auth`               |
| device_info_plus, package_info_plus      | handled in `tvos/Runner/AppDelegate.swift` | Ensemble                      |

`device_info_plus_tvos` and `package_info_plus_tvos` exist, but they need newer versions than the ones Ensemble uses. Until Ensemble upgrades, the starter's `AppDelegate.swift` answers those two plugins' calls itself.

### No Apple TV version

These plugins have no Apple TV version on pub.dev (checked 2026-12-02). The app still builds and starts without them; a feature that uses one fails when it's called (`MissingPluginException`). Where Apple TV doesn't have the feature at all, the note says so.

**Used by Ensemble itself:**

| Plugin                                | Note                                |
| ------------------------------------- | ----------------------------------- |
| webview_flutter, flutter_inappwebview | tvOS has no WebKit                  |
| local_auth                            | Apple TV has no Face ID or Touch ID |
| share_plus, flutter_share_receiver    | tvOS has no share sheet             |
| workmanager                           | Ensemble skips it on Apple TV       |
| app_links                             |                                     |
| flutter_local_notifications           |                                     |
| fluttertoast                          |                                     |
| sensors_plus                          |                                     |
| open_settings_plus                    |                                     |
| rate_my_app                           |                                     |
| safe_device, flutter_security_checker |                                     |
| pointer_interceptor                   |                                     |
| ensemble_app_badger, ensemble_otp     |                                     |

**Used by modules:**

| Module                     | Plugins without an Apple TV version                                           |
| -------------------------- | ----------------------------------------------------------------------------- |
| `ensemble_auth`            | google_sign_in, sign_in_with_apple, flutter_web_auth_2                        |
| `ensemble_camera`          | camera, image_picker, geolocator (Apple TV has no camera)                     |
| `ensemble_face_camera`     | face_camera, camera, image_picker, google_mlkit_face_detection                |
| `ensemble_qr_scanner`      | mobile_scanner (Apple TV has no camera)                                       |
| `ensemble_location`        | geolocator, google_maps_flutter (no Google Maps SDK for tvOS)                 |
| `ensemble_contacts`        | flutter_contacts, fast_contacts                                               |
| `ensemble_connect`         | plaid_flutter                                                                 |
| `ensemble_file_manager`    | file_picker, vision_gallery_saver                                             |
| `ensemble_deeplink`        | flutter_branch_sdk                                                            |
| `ensemble_network_info`    | network_info_plus, geolocator                                                 |
| `ensemble_wifi`            | plugin_wifi_connect, geolocator                                               |
| `ensemble_bluetooth`       | flutter_blue_plus, permission_handler                                         |
| `ensemble_moengage`        | moengage_flutter (and its cards, inbox, geofence plugins), permission_handler |
| `ensemble_adobe_analytics` | flutter_aepcore and the other flutter_aep\* plugins                           |
| `ensemble_stripe`          | flutter_stripe                                                                |

`ensemble_chat` and `ensemble_bracket` have no native plugins of their own.

## 10. Notes

- **Flutter versions.** With the Apple TV block turned on, `pub get` needs Dart 3.10 or newer (Flutter 3.38+). With it off (the default), nothing changes for other Flutter versions.
- **Other platforms.** With the Apple TV block turned on, normal `flutter build apk`, `flutter build ios` and `flutter build web --no-tree-shake-icons` still work; the Apple TV plugins only register in flutter-tvos builds.
- **Generated files.** The first build adds CocoaPods to the Xcode project; `tvos/Flutter`, `tvos/Pods`, `Podfile.lock` and the generated plugin files are ignored by git.
