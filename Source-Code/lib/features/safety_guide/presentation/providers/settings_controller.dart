import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../domain/entities/quiz_attempt.dart';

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
  Set<String> _completedLessonIds = {};
  Set<String> _savedLessonIds = {};
  Map<String, int> _quizBestScores = {};
  List<QuizAttempt> _quizHistory = const [];

  ThemeMode get themeMode => _themeMode;
  bool get strictDetection => _strictDetection;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasSkippedOnboarding => _hasSkippedOnboarding;
  List<String> get onboardingGoals => List.unmodifiable(_onboardingGoals);
  Set<String> get completedSafetyTipIds =>
      Set.unmodifiable(_completedSafetyTipIds);
  Set<String> get completedLessonIds => Set.unmodifiable(_completedLessonIds);
  Set<String> get savedLessonIds => Set.unmodifiable(_savedLessonIds);
  List<QuizAttempt> get quizHistory => List.unmodifiable(_quizHistory);

  bool isSafetyTipCompleted(String tipId) =>
      _completedSafetyTipIds.contains(tipId);

  bool isLessonCompleted(String lessonId) =>
      _completedLessonIds.contains(lessonId);

  bool isLessonSaved(String lessonId) => _savedLessonIds.contains(lessonId);

  int get completedSafetyTipCount => _completedSafetyTipIds.length;
  int get completedLessonCount => _completedLessonIds.length;
  int get savedLessonCount => _savedLessonIds.length;
  int get quizAttemptCount => _quizHistory.length;

  int? bestQuizScoreFor(String difficultyKey) => _quizBestScores[difficultyKey];

  /// Saves [score] for [difficultyKey] if it beats the stored best score.
  /// Returns `true` when a new high score is recorded.
  Future<bool> recordQuizScore(String difficultyKey, int score) async {
    final previous = _quizBestScores[difficultyKey];
    if (previous != null && score <= previous) return false;
    final updated = Map<String, int>.from(_quizBestScores);
    updated[difficultyKey] = score;
    _quizBestScores = updated;
    notifyListeners();
    final encoded = updated.entries.map((e) => '${e.key}:${e.value}').toList();
    await _prefs.setStringList(StorageKeys.quizBestScores, encoded);
    return true;
  }

  /// Automatically appends a completed quiz attempt to persistent history
  /// and updates the best score for [difficultyKey].
  /// Returns `true` when a new high score is achieved.
  Future<bool> recordQuizAttempt({
    required String difficultyKey,
    required int score,
    required int totalQuestions,
  }) async {
    final now = DateTime.now();
    final attempt = QuizAttempt(
      id: 'quiz_${now.microsecondsSinceEpoch}',
      difficultyName: difficultyKey,
      score: score,
      totalQuestions: totalQuestions,
      completedAt: now,
    );

    final previous = _quizBestScores[difficultyKey];
    final isNewBest = previous == null || score > previous;
    if (isNewBest) {
      final updatedScores = Map<String, int>.from(_quizBestScores);
      updatedScores[difficultyKey] = score;
      _quizBestScores = updatedScores;
    }

    _quizHistory = [attempt, ..._quizHistory].take(50).toList();
    notifyListeners();

    await _prefs.setString(
      StorageKeys.quizHistory,
      jsonEncode(_quizHistory.map((item) => item.toJson()).toList()),
    );
    if (isNewBest) {
      final encoded = _quizBestScores.entries
          .map((e) => '${e.key}:${e.value}')
          .toList();
      await _prefs.setStringList(StorageKeys.quizBestScores, encoded);
    }
    return isNewBest;
  }

  Future<void> clearQuizHistory() async {
    _quizHistory = const [];
    notifyListeners();
    await _prefs.remove(StorageKeys.quizHistory);
  }

  Future<void> toggleLessonSaved(String lessonId) async {
    final updated = Set<String>.from(_savedLessonIds);
    if (!updated.remove(lessonId)) {
      updated.add(lessonId);
    }
    _savedLessonIds = updated;
    notifyListeners();
    await _prefs.setStringList(
      StorageKeys.savedLessons,
      _savedLessonIds.toList()..sort(),
    );
  }

  int completedLessonsIn(Iterable<String> lessonIds) =>
      lessonIds.where(_completedLessonIds.contains).length;

  double lessonProgressFor(List<String> lessonIds) {
    if (lessonIds.isEmpty) return 0;
    return (completedLessonsIn(lessonIds) / lessonIds.length).clamp(0.0, 1.0);
  }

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
    final storedLessons = _prefs.getStringList(StorageKeys.completedLessons);
    if (storedLessons != null) {
      _completedLessonIds = storedLessons.toSet();
    }
    final storedSaved = _prefs.getStringList(StorageKeys.savedLessons);
    if (storedSaved != null) {
      _savedLessonIds = storedSaved.toSet();
    }
    final storedScores = _prefs.getStringList(StorageKeys.quizBestScores);
    if (storedScores != null) {
      final parsed = <String, int>{};
      for (final entry in storedScores) {
        final parts = entry.split(':');
        if (parts.length == 2) {
          final value = int.tryParse(parts[1]);
          if (value != null) parsed[parts[0]] = value;
        }
      }
      _quizBestScores = parsed;
    }
    final rawHistory = _prefs.getString(StorageKeys.quizHistory);
    if (rawHistory != null && rawHistory.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawHistory);
        if (decoded is List) {
          _quizHistory = decoded
              .whereType<Map<String, dynamic>>()
              .map(QuizAttempt.fromJson)
              .toList();
        }
      } catch (_) {
        _quizHistory = const [];
      }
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

  /// Toggles completion for a single lesson and keeps its parent module's
  /// completion status synchronized when [moduleId] and [moduleLessonIds] are provided.
  Future<void> toggleLessonCompleted(
    String lessonId, {
    String? moduleId,
    List<String>? moduleLessonIds,
  }) async {
    final updatedLessons = Set<String>.from(_completedLessonIds);
    if (!updatedLessons.remove(lessonId)) {
      updatedLessons.add(lessonId);
    }
    _completedLessonIds = updatedLessons;

    var moduleUpdated = false;
    if (moduleId != null &&
        moduleLessonIds != null &&
        moduleLessonIds.isNotEmpty) {
      final allLessonsDone = moduleLessonIds.every(_completedLessonIds.contains);
      final updatedTips = Set<String>.from(_completedSafetyTipIds);
      if (allLessonsDone) {
        moduleUpdated = updatedTips.add(moduleId);
      } else {
        moduleUpdated = updatedTips.remove(moduleId);
      }
      if (moduleUpdated) {
        _completedSafetyTipIds = updatedTips;
      }
    }

    notifyListeners();
    await _prefs.setStringList(
      StorageKeys.completedLessons,
      _completedLessonIds.toList()..sort(),
    );
    if (moduleUpdated) {
      await _prefs.setStringList(
        StorageKeys.completedSafetyTips,
        _completedSafetyTipIds.toList()..sort(),
      );
    }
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
