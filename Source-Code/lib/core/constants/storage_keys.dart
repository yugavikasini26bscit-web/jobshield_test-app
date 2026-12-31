/// Keys used for offline persistence via SharedPreferences.
abstract final class StorageKeys {
  static const String scanHistory = 'jobshield_scan_history_v1';
  static const String themeMode = 'jobshield_theme_mode_v1';
  static const String strictDetection = 'jobshield_strict_detection_v1';
  static const String onboardingComplete = 'jobshield_onboarding_complete_v1';
  static const String onboardingSkipped = 'jobshield_onboarding_skipped_v1';
  static const String onboardingGoals = 'jobshield_onboarding_goals_v1';
  static const String completedSafetyTips =
      'jobshield_completed_safety_tips_v1';
  static const String completedLessons = 'jobshield_completed_lessons_v1';
  static const String savedLessons = 'jobshield_saved_lessons_v1';
  static const String quizBestScores = 'jobshield_quiz_best_scores_v1';
  static const String quizHistory = 'jobshield_quiz_history_v1';
  static const String authAccounts = 'jobshield_auth_accounts_v1';
  static const String authCurrentUser = 'jobshield_auth_current_user_v1';
}
