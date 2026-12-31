import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';

/// Persists user preferences such as theme mode and strict detection mode.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  bool _strictDetection = true;

  ThemeMode get themeMode => _themeMode;
  bool get strictDetection => _strictDetection;

  Future<void> load() async {
    final storedTheme = _prefs.getString(StorageKeys.themeMode);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == storedTheme,
      orElse: () => ThemeMode.system,
    );
    _strictDetection = _prefs.getBool(StorageKeys.strictDetection) ?? true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(StorageKeys.themeMode, mode.name);
  }

  Future<void> setStrictDetection(bool enabled) async {
    _strictDetection = enabled;
    notifyListeners();
    await _prefs.setBool(StorageKeys.strictDetection, enabled);
  }
}
