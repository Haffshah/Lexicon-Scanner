import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences for persisting local session data.
/// All keys are private constants — never reference raw strings from outside.
class LocalSession {
  LocalSession._();

  // ─── Keys ─────────────────────────────────────────────────────────────────────
  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyThemeDark      = 'theme_dark';
  static const String _keyUserId         = 'user_id';

  static SharedPreferences? _prefs;

  // ─── Init (call once at app startup) ─────────────────────────────────────────
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ─── Onboarding ───────────────────────────────────────────────────────────────
  static Future<void> setOnboardingDone(bool value) async =>
      await _prefs?.setBool(_keyOnboardingDone, value);

  static bool getOnboardingDone() =>
      _prefs?.getBool(_keyOnboardingDone) ?? false;

  // ─── Theme ────────────────────────────────────────────────────────────────────
  static Future<void> setIsAppThemeDark(bool value) async =>
      await _prefs?.setBool(_keyThemeDark, value);

  static bool? getIsAppThemeDark() =>
      _prefs?.getBool(_keyThemeDark);

  // ─── User ─────────────────────────────────────────────────────────────────────
  static Future<void> setUserId(String id) async =>
      await _prefs?.setString(_keyUserId, id);

  static String? getUserId() =>
      _prefs?.getString(_keyUserId);

  // ─── Clear all ────────────────────────────────────────────────────────────────
  static Future<void> clear() async => await _prefs?.clear();
}
