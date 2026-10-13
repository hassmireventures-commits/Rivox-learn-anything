import 'package:flutter/services.dart';

/// Blocks screenshots and screen recordings on Android while a written test is open.
class ScreenSecure {
  ScreenSecure._();

  static const _channel = MethodChannel('aiquiz/screen_secure');

  static Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setSecure', {'on': enabled});
    } catch (_) {
      // iOS and desktop have no FLAG_SECURE hook. The written tab still blocks selection.
    }
  }
}
