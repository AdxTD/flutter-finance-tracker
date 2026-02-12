import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/core/theme/theme_service.dart';

/// Cubit for managing application theme mode
class ThemeCubit extends Cubit<ThemeMode> {
  final ThemeService _themeService;

  ThemeCubit(this._themeService) : super(ThemeMode.system) {
    _loadTheme();
  }

  /// Load the saved theme preference
  void _loadTheme() {
    final isDark = _themeService.getThemeMode();
    if (isDark == null) {
      emit(ThemeMode.system);
    } else {
      emit(isDark ? ThemeMode.dark : ThemeMode.light);
    }
  }

  /// Toggle between light and dark theme
  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _themeService.saveThemeMode(newMode == ThemeMode.dark);
    emit(newMode);
  }

  /// Set a specific theme mode
  Future<void> setTheme(ThemeMode mode) async {
    if (mode == ThemeMode.system) {
      // For system mode, we don't save a preference
      emit(ThemeMode.system);
    } else {
      await _themeService.saveThemeMode(mode == ThemeMode.dark);
      emit(mode);
    }
  }
}
