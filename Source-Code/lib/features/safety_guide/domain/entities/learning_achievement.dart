import 'quiz_attempt.dart';

/// Represents a milestone achievement badge earned through JobShield learning.
class LearningAchievement {
  const LearningAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.currentProgress,
    required this.targetProgress,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final int currentProgress;
  final int targetProgress;
  final bool unlocked;

  double get progressRatio => targetProgress <= 0
      ? 0.0
      : (currentProgress / targetProgress).clamp(0.0, 1.0);
}

/// Evaluates all learning achievements dynamically from saved user progress.
abstract final class AchievementCalculator {
  static List<LearningAchievement> evaluate({
    required int completedLessonsCount,
    required int completedTopicsCount,
    required int totalTopicsCount,
    required int savedLessonsCount,
    required List<QuizAttempt> quizHistory,
  }) {
    final totalAttempts = quizHistory.length;
    final hasProScore = quizHistory.any((attempt) => attempt.percent >= 80);

    return [
      LearningAchievement(
        id: 'first_lesson',
        title: 'First Step',
        description: 'Complete your very first safety lesson.',
        currentProgress: completedLessonsCount.clamp(0, 1),
        targetProgress: 1,
        unlocked: completedLessonsCount >= 1,
      ),
      LearningAchievement(
        id: 'bookmark_collector',
        title: 'Smart Saver',
        description: 'Bookmark 3 lessons for quick future review.',
        currentProgress: savedLessonsCount.clamp(0, 3),
        targetProgress: 3,
        unlocked: savedLessonsCount >= 3,
      ),
      LearningAchievement(
        id: 'topic_explorer',
        title: 'Topic Explorer',
        description: 'Complete 2 full safety topic modules.',
        currentProgress: completedTopicsCount.clamp(0, 2),
        targetProgress: 2,
        unlocked: completedTopicsCount >= 2,
      ),
      LearningAchievement(
        id: 'quiz_starter',
        title: 'Quiz Challenger',
        description: 'Finish your first Scam Defense Quiz.',
        currentProgress: totalAttempts.clamp(0, 1),
        targetProgress: 1,
        unlocked: totalAttempts >= 1,
      ),
      LearningAchievement(
        id: 'scam_proof_pro',
        title: 'Scam-Proof Pro',
        description: 'Score 80% or higher on any quiz level.',
        currentProgress: hasProScore ? 1 : 0,
        targetProgress: 1,
        unlocked: hasProScore,
      ),
      LearningAchievement(
        id: 'defense_master',
        title: 'Defense Master',
        description: 'Master every single JobShield topic module.',
        currentProgress: completedTopicsCount.clamp(0, totalTopicsCount),
        targetProgress: totalTopicsCount,
        unlocked: totalTopicsCount > 0 && completedTopicsCount >= totalTopicsCount,
      ),
    ];
  }
}
