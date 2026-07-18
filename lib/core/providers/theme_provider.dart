import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    _loadTheme();
  }

  static const String _themeModeKey = 'theme_mode';

  ThemeMode _currentTheme = ThemeMode.light;

  ThemeMode get currentTheme => _currentTheme;

  bool get isDarkMode => _currentTheme == ThemeMode.dark;

  Future<void> toggleTheme() async {
    final nextTheme = _currentTheme == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(nextTheme);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _currentTheme = mode;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_themeModeKey, mode.index);
  }

  Future<void> _loadTheme() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedIndex = preferences.getInt(_themeModeKey);
      if (savedIndex != null && savedIndex >= 0 && savedIndex < ThemeMode.values.length) {
        _currentTheme = ThemeMode.values[savedIndex];
      }
    } finally {
      notifyListeners();
    }
  }
}