import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing theme persistence
class ThemeService {
  static const String _themeKey = 'theme_mode';
  final SharedPreferences _prefs;

  ThemeService(this._prefs);

  /// Get the saved theme mode (true for dark, false for light)
  /// Returns null if no preference is saved
  bool? getThemeMode() {
    return _prefs.getBool(_themeKey);
  }

  /// Save the theme mode preference
  /// [isDark] - true for dark mode, false for light mode
  Future<void> saveThemeMode(bool isDark) async {
    await _prefs.setBool(_themeKey, isDark);
  }
}
