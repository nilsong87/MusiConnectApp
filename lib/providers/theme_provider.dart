
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme');
    if (theme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (theme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  void toggleTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    if (isDarkMode) {
      _themeMode = ThemeMode.dark;
      await prefs.setString('theme', 'dark');
    } else {
      _themeMode = ThemeMode.light;
      await prefs.setString('theme', 'light');
    }
    notifyListeners();
  }

  void setSystemTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = ThemeMode.system;
    await prefs.setString('theme', 'system');
    notifyListeners();
  }
}
