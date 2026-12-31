import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';

/// Persists user preferences including theme, detection strictness, and onboarding state.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  bool _strictDetection = true;
  bool _hasCompletedOnboarding = false;
  bool _hasSkippedOnboarding = false;
  List<String> _onboardingGoals = const ['Internships'];
  Set<String> _completedSafetyTipIds = {};

  ThemeMode get themeMode => _themeMode;
  bool get strictDetection => _strictDetection;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasSkippedOnboarding => _hasSkippedOnboarding;
  List<String> get onboardingGoals => List.unmodifiable(_onboardingGoals);
  Set<String> get completedSafetyTipIds =>
      Set.unmodifiable(_completedSafetyTipIds);

  bool isSafetyTipCompleted(String tipId) =>
      _completedSafetyTipIds.contains(tipId);

  int get completedSafetyTipCount => _completedSafetyTipIds.length;

  double safetyLearningProgress(int totalTips) {
    if (totalTips <= 0) return 0;
    return (_completedSafetyTipIds.length / totalTips).clamp(0.0, 1.0);
  }

  Future<void> load() async {
    final storedTheme = _prefs.getString(StorageKeys.themeMode);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == storedTheme,
      orElse: () => ThemeMode.system,
    );
    _strictDetection = _prefs.getBool(StorageKeys.strictDetection) ?? true;
    _hasCompletedOnboarding =
        _prefs.getBool(StorageKeys.onboardingComplete) ?? false;
    _hasSkippedOnboarding =
        _prefs.getBool(StorageKeys.onboardingSkipped) ?? false;
    final storedGoals = _prefs.getStringList(StorageKeys.onboardingGoals);
    if (storedGoals != null && storedGoals.isNotEmpty) {
      _onboardingGoals = List<String>.from(storedGoals);
    }
    final storedTips = _prefs.getStringList(StorageKeys.completedSafetyTips);
    if (storedTips != null) {
      _completedSafetyTipIds = storedTips.toSet();
    }
    notifyListeners();
  }

  Future<void> toggleSafetyTipCompleted(String tipId) async {
    final updated = Set<String>.from(_completedSafetyTipIds);
    if (!updated.remove(tipId)) {
      updated.add(tipId);
    }
    _completedSafetyTipIds = updated;
    notifyListeners();
    await _prefs.setStringList(
      StorageKeys.completedSafetyTips,
      _completedSafetyTipIds.toList()..sort(),
    );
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

  Future<void> setOnboardingGoals(Iterable<String> goals) async {
    final cleaned = goals
        .map((g) => g.trim())
        .where((g) => g.isNotEmpty)
        .toList();
    if (cleaned.isEmpty) return;
    _onboardingGoals = cleaned;
    notifyListeners();
    await _prefs.setStringList(StorageKeys.onboardingGoals, cleaned);
  }

  Future<void> completeOnboarding({Iterable<String>? selectedGoals}) async {
    if (selectedGoals != null) {
      final cleaned = selectedGoals
          .map((g) => g.trim())
          .where((g) => g.isNotEmpty)
          .toList();
      if (cleaned.isNotEmpty) {
        _onboardingGoals = cleaned;
        await _prefs.setStringList(StorageKeys.onboardingGoals, cleaned);
      }
    }
    _hasCompletedOnboarding = true;
    _hasSkippedOnboarding = false;
    notifyListeners();
    await _prefs.setBool(StorageKeys.onboardingComplete, true);
    await _prefs.setBool(StorageKeys.onboardingSkipped, false);
  }

  Future<void> skipOnboarding({Iterable<String>? selectedGoals}) async {
    if (selectedGoals != null) {
      final cleaned = selectedGoals
          .map((g) => g.trim())
          .where((g) => g.isNotEmpty)
          .toList();
      if (cleaned.isNotEmpty) {
        _onboardingGoals = cleaned;
        await _prefs.setStringList(StorageKeys.onboardingGoals, cleaned);
      }
    }
    _hasCompletedOnboarding = true;
    _hasSkippedOnboarding = true;
    notifyListeners();
    await _prefs.setBool(StorageKeys.onboardingComplete, true);
    await _prefs.setBool(StorageKeys.onboardingSkipped, true);
  }

  Future<void> resetOnboarding() async {
    _hasCompletedOnboarding = false;
    _hasSkippedOnboarding = false;
    notifyListeners();
    await _prefs.setBool(StorageKeys.onboardingComplete, false);
    await _prefs.setBool(StorageKeys.onboardingSkipped, false);
  }
}
