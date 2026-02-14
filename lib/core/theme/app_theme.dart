import 'package:flutter/material.dart';

/// App theme configuration with Material 3 support
class AppTheme {
  // Color scheme for light mode
  static const _lightColorScheme = ColorScheme.light(
    primary: Color(0xFF6750A4),
    secondary: Color(0xFF625B71),
    tertiary: Color(0xFF7D5260),
    surface: Color(0xFFFEF7FF),
    error: Color(0xFFB3261E),
  );

  // Color scheme for dark mode
  static const _darkColorScheme = ColorScheme.dark(
    primary: Color(0xFFD0BCFF),
    secondary: Color(0xFFCCC2DC),
    tertiary: Color(0xFFEFB8C8),
    surface: Color(0xFF1C1B1F),
    error: Color(0xFFF2B8B5),
  );

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightColorScheme,
      brightness: Brightness.light,
    );
  }

  /// Dark theme configuration
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _darkColorScheme,
      brightness: Brightness.dark,
    );
  }
}
