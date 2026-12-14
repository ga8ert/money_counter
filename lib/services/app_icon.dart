import 'package:flutter/services.dart';

/// Home-screen icon that matches the app theme.
///
/// iOS: alternate icons; with no theme picked the primary icon follows the
/// phone's light/dark mode by itself (iOS 18+).
/// Android: launcher aliases with a white and a black icon, switched when
/// the app goes to the background (following the phone when no theme is
/// picked).
class AppIcon {
  static const _channel = MethodChannel('money_counter/app_icon');

  /// [theme]: 'light' / 'dark' when picked in the app; null = the phone's.
  static Future<void> apply(String? theme) async {
    try {
      await _channel.invokeMethod<void>('setIcon', theme);
    } on MissingPluginException {
      // Tests and other platforms: no icon switching.
    } on PlatformException {
      // Refused (e.g. iOS while in background): keep the current icon.
    }
  }
}
