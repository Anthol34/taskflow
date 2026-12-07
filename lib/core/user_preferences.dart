import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  UserPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _nameKey = 'user_name';
  static const _darkModeKey = 'dark_mode';

  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? 'Estudiante';

  Future<void> saveName(String name) async {
    await _preferences.setString(_nameKey, name.trim());
  }

  Future<bool> readDarkMode() async =>
      await _preferences.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) async {
    await _preferences.setBool(_darkModeKey, isDark);
  }
}

class UserPreferencesController extends ChangeNotifier {
  UserPreferencesController(this._preferences);

  final UserPreferences _preferences;

  String _userName = 'Estudiante';
  bool _isDarkMode = false;
  bool _isLoaded = false;

  String get userName => _userName;
  bool get isDarkMode => _isDarkMode;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    _userName = await _preferences.readName();
    _isDarkMode = await _preferences.readDarkMode();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> saveName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _preferences.saveName(trimmed);
    _userName = trimmed;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    await _preferences.saveDarkMode(value);
    _isDarkMode = value;
    notifyListeners();
  }
}

