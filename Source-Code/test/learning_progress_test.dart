import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/safety_guide/domain/entities/learning_achievement.dart';
import 'package:jobshield/features/safety_guide/presentation/providers/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Saved lessons, quiz history & achievements', () {
    test('persists saved lessons and quiz history across reloads', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SettingsController(prefs);
      await controller.load();

      expect(controller.savedLessonCount, 0);
      expect(controller.quizHistory, isEmpty);

      await controller.toggleLessonSaved('verify_email_domains');
      await controller.toggleLessonSaved('pay_no_registration_fee');
      expect(controller.isLessonSaved('verify_email_domains'), isTrue);
      expect(controller.savedLessonCount, 2);

      final isFirstBest = await controller.recordQuizAttempt(
        difficultyKey: 'easy',
        score: 3,
        totalQuestions: 5,
      );
      expect(isFirstBest, isTrue);

      final isSecondBest = await controller.recordQuizAttempt(
        difficultyKey: 'easy',
        score: 5,
        totalQuestions: 5,
      );
      expect(isSecondBest, isTrue);
      expect(controller.quizHistory.length, 2);
      expect(controller.quizHistory.first.score, 5);
      expect(controller.bestQuizScoreFor('easy'), 5);

      // Reload verifies automatic persistence
      final reloaded = SettingsController(prefs);
      await reloaded.load();
      expect(reloaded.savedLessonCount, 2);
      expect(reloaded.isLessonSaved('verify_email_domains'), isTrue);
      expect(reloaded.quizHistory.length, 2);
      expect(reloaded.quizHistory.first.percent, 100);
      expect(reloaded.bestQuizScoreFor('easy'), 5);

      // Clearing quiz history preserves saved lessons
      await reloaded.clearQuizHistory();
      expect(reloaded.quizHistory, isEmpty);
      expect(reloaded.savedLessonCount, 2);
    });

    test('computes achievements dynamically from user progress', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SettingsController(prefs);
      await controller.load();

      await controller.toggleLessonSaved('l1');
      await controller.toggleLessonSaved('l2');
      await controller.toggleLessonSaved('l3');
      await controller.recordQuizAttempt(
        difficultyKey: 'medium',
        score: 4,
        totalQuestions: 5,
      );

      final achievements = AchievementCalculator.evaluate(
        completedLessonsCount: 4,
        completedTopicsCount: 2,
        totalTopicsCount: 4,
        savedLessonsCount: controller.savedLessonCount,
        quizHistory: controller.quizHistory,
      );

      bool isUnlocked(String id) =>
          achievements.firstWhere((a) => a.id == id).unlocked;

      expect(isUnlocked('first_lesson'), isTrue);
      expect(isUnlocked('bookmark_collector'), isTrue);
      expect(isUnlocked('topic_explorer'), isTrue);
      expect(isUnlocked('quiz_starter'), isTrue);
      expect(isUnlocked('scam_proof_pro'), isTrue);
      expect(isUnlocked('defense_master'), isFalse);
    });
  });
}
