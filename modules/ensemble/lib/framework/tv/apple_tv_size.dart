import 'package:flutter/widgets.dart';

/// Environment variable that makes an Apple TV app look the same size as on
/// Android TV. Set it to `true` in the app's environment variables (Studio,
/// `.env.config` or `environmentVariables` in ensemble-config.yaml).
///
/// Apple TV gives Flutter a 1920x1080 screen, Android TV 960x540, so the same
/// screens are drawn at half the size on Apple TV. Off by default: an app that
/// embeds Ensemble may already scale its Apple TV UI itself.
const appleTVAndroidTVSizeVariable = 'APPLE_TV_ANDROID_TV_SIZE';

/// Whether [appleTVAndroidTVSizeVariable] is `true`. [overrides] (local
/// config) wins over [variables] (the app's environment variables).
bool appleTVAndroidTVSizeEnabled(
    Map<String, dynamic>? overrides, Map<String, dynamic>? variables) {
  final value = overrides?[appleTVAndroidTVSizeVariable] ??
      variables?[appleTVAndroidTVSizeVariable];
  return value == true || value?.toString().toLowerCase() == 'true';
}

/// Lays [child] out at half the screen size (Android TV's 960x540 on a 1080p
/// Apple TV) and scales it up 2x to fill the screen.
///
/// The exact 2x keeps text and icons sharp: FittedBox re-renders the child at
/// the final scale. Don't give it a filterQuality, which would scale a bitmap
/// and blur the whole UI. Safe-area padding is halved too, so it keeps its
/// real size on screen.
class AppleTVAndroidTVSize extends StatelessWidget {
  const AppleTVAndroidTVSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final size = data.size / 2;
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: MediaQuery(
          data: data.copyWith(
            size: size,
            devicePixelRatio: data.devicePixelRatio * 2,
            padding: data.padding / 2,
            viewPadding: data.viewPadding / 2,
            viewInsets: data.viewInsets / 2,
          ),
          child: child,
        ),
      ),
    );
  }
}
