import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  static const String _keyFirstTime = "_isFirstTime";

  /// Save first time flag
  static Future<void> setFirstTime(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstTime, value);
  }

  /// Get first time flag
  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFirstTime) ?? true;
  }
}
