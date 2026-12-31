import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../data/repositories/learning_modules_repository.dart';
import '../../domain/entities/learning_achievement.dart';
import '../../domain/entities/learning_module.dart';
import '../../domain/entities/quiz_attempt.dart';
import '../providers/settings_controller.dart';

enum _ProgressTab { saved, topics, quizzes }

/// Unified progress hub showing saved lessons, completed topics, quiz history,
/// and dynamically unlocked learning achievements. All progress auto-saves offline.
class LearningProgressScreen extends StatefulWidget {
  const LearningProgressScreen({super.key});

  @override
  State<LearningProgressScreen> createState() => _LearningProgressScreenState();
}

class _LearningProgressScreenState extends State<LearningProgressScreen> {
  _ProgressTab _activeTab = _ProgressTab.saved;

  Future<void> _confirmClearQuizHistory(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear quiz history?'),
        content: const Text(
          'This removes your past quiz attempts. Best scores and saved lessons remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<SettingsController>().clearQuizHistory();
    }
  }

  IconData _achievementIcon(String id) => switch (id) {
    'first_lesson' => Icons.menu_book_rounded,
    'bookmark_collector' => Icons.bookmark_rounded,
    'topic_explorer' => Icons.explore_rounded,
    'quiz_starter' => Icons.quiz_rounded,
    'scam_proof_pro' => Icons.workspace_premium_rounded,
    'defense_master' => Icons.military_tech_rounded,
    _ => Icons.emoji_events_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final repo = context.read<LearningModulesRepository>();
    final settings = context.watch<SettingsController>();
    final modules = repo.getModules();
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    final totalLessons = repo.totalLessons;
    final allLessonIds = [for (final m in modules) ...m.lessonIds];
    final completedLessonsCount = settings.completedLessonsIn(allLessonIds);
    final completedTopicsCount = modules
        .where(
          (m) => settings.completedLessonsIn(m.lessonIds) == m.lessons.length,
        )
        .length;
    final overallProgress =
        totalLessons == 0 ? 0.0 : completedLessonsCount / totalLessons;

    // Resolve saved lesson records with their parent module context
    final savedEntries = <({LearningModule module, LearningLesson lesson})>[];
    for (final module in modules) {
      for (final lesson in module.lessons) {
        if (settings.isLessonSaved(lesson.id)) {
          savedEntries.add((module: module, lesson: lesson));
        }
      }
    }

    final achievements = AchievementCalculator.evaluate(
      completedLessonsCount: completedLessonsCount,
      completedTopicsCount: completedTopicsCount,
      totalTopicsCount: modules.length,
      savedLessonsCount: savedEntries.length,
      quizHistory: settings.quizHistory,
    );
    final unlockedCount = achievements.where((a) => a.unlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        actions: [
          if (_activeTab == _ProgressTab.quizzes &&
              settings.quizHistory.isNotEmpty)
            IconButton(
              tooltip: 'Clear quiz history',
              onPressed: () => _confirmClearQuizHistory(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero auto-saved progress banner
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: tokens.heroGradient,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.heroGradient.first.withValues(
                          alpha: 0.24,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AUTO-SAVED OFFLINE',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Your Learning Journey',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              '${(overallProgress * 100).round()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: overallProgress,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.lg,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _HeroStat(
                            value: '${savedEntries.length}',
                            label: 'Saved',
                          ),
                          _HeroStat(
                            value: '$completedTopicsCount/${modules.length}',
                            label: 'Topics Done',
                          ),
                          _HeroStat(
                            value: '${settings.quizHistory.length}',
                            label: 'Quizzes',
                          ),
                          _HeroStat(
                            value: '$unlockedCount/${achievements.length}',
                            label: 'Badges',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                // Achievements section
                AppSectionHeader(
                  title: 'Achievements',
                  subtitle:
                      '$unlockedCount of ${achievements.length} badges unlocked',
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = AppSpacing.md;
                    final columns = constraints.maxWidth >= 760
                        ? 3
                        : constraints.maxWidth >= 460
                        ? 2
                        : 1;
                    final width =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final achievement in achievements)
                          SizedBox(
                            width: width,
                            child: _AchievementCard(
                              achievement: achievement,
                              icon: _achievementIcon(achievement.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                // Organized tabs
                SegmentedButton<_ProgressTab>(
                  segments: const [
                    ButtonSegment(
                      value: _ProgressTab.saved,
                      label: Text('Saved'),
                      icon: Icon(Icons.bookmark_outline_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: _ProgressTab.topics,
                      label: Text('Topics'),
                      icon: Icon(Icons.check_circle_outline_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: _ProgressTab.quizzes,
                      label: Text('Quizzes'),
                      icon: Icon(Icons.history_edu_rounded, size: 17),
                    ),
                  ],
                  selected: {_activeTab},
                  onSelectionChanged: (selection) {
                    setState(() => _activeTab = selection.first);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                switch (_activeTab) {
                  _ProgressTab.saved => _buildSavedTab(
                    context,
                    savedEntries,
                    settings,
                    colors,
                    tokens,
                    textTheme,
                  ),
                  _ProgressTab.topics => _buildTopicsTab(
                    context,
                    modules,
                    settings,
                    colors,
                    tokens,
                    textTheme,
                  ),
                  _ProgressTab.quizzes => _buildQuizHistoryTab(
                    context,
                    settings.quizHistory,
                    colors,
                    tokens,
                    textTheme,
                  ),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedTab(
    BuildContext context,
    List<({LearningModule module, LearningLesson lesson})> savedEntries,
    SettingsController settings,
    ColorScheme colors,
    JobShieldThemeTokens tokens,
    TextTheme textTheme,
  ) {
    if (savedEntries.isEmpty) {
      return AppEmptyState(
        icon: Icons.bookmark_border_rounded,
        title: 'No saved lessons yet',
        message:
            'Tap the bookmark icon on any lesson inside Learning Modules to keep it here for quick revision.',
        actionLabel: 'Browse Modules',
        onAction: () => context.push(AppRoutes.learn),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < savedEntries.length; i++) ...[
          AppCard(
            onTap: () => context.push(
              AppRoutes.moduleDetailPath(savedEntries[i].module.id),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.bookmark_rounded,
                    color: colors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        savedEntries[i].module.category.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        savedEntries[i].lesson.title,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        settings.isLessonCompleted(savedEntries[i].lesson.id)
                            ? 'Completed · ${savedEntries[i].lesson.durationMinutes} min'
                            : 'In queue · ${savedEntries[i].lesson.durationMinutes} min',
                        style: textTheme.bodySmall?.copyWith(
                          color: settings.isLessonCompleted(
                            savedEntries[i].lesson.id,
                          )
                              ? tokens.safeColor
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove bookmark',
                  onPressed: () =>
                      settings.toggleLessonSaved(savedEntries[i].lesson.id),
                  icon: Icon(
                    Icons.bookmark_remove_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (i != savedEntries.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildTopicsTab(
    BuildContext context,
    List<LearningModule> modules,
    SettingsController settings,
    ColorScheme colors,
    JobShieldThemeTokens tokens,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        for (var i = 0; i < modules.length; i++) ...[
          Builder(
            builder: (context) {
              final module = modules[i];
              final done = settings.completedLessonsIn(module.lessonIds);
              final total = module.lessons.length;
              final progress = total == 0 ? 0.0 : done / total;
              final isMastered = done == total && total > 0;
              final accent = isMastered ? tokens.safeColor : colors.primary;

              return AppCard(
                onTap: () =>
                    context.push(AppRoutes.moduleDetailPath(module.id)),
                padding: const EdgeInsets.all(AppSpacing.lg),
                borderColor: isMastered
                    ? tokens.safeColor.withValues(alpha: 0.36)
                    : tokens.borderColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isMastered
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: accent,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            module.title,
                            style: textTheme.titleSmall,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            isMastered ? 'MASTERED' : '$done / $total',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: accent,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: tokens.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${module.category} · ${(progress * 100).round()}% completed',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            },
          ),
          if (i != modules.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildQuizHistoryTab(
    BuildContext context,
    List<QuizAttempt> history,
    ColorScheme colors,
    JobShieldThemeTokens tokens,
    TextTheme textTheme,
  ) {
    if (history.isEmpty) {
      return AppEmptyState(
        icon: Icons.quiz_outlined,
        title: 'No quiz attempts yet',
        message:
            'Complete a Scam Defense Quiz on Easy, Medium, or Hard to track your scores and unlock badges.',
        actionLabel: 'Take a Quiz',
        onAction: () => context.push(AppRoutes.quiz),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < history.length; i++) ...[
          Builder(
            builder: (context) {
              final attempt = history[i];
              final accent = attempt.percent >= 80
                  ? tokens.safeColor
                  : attempt.percent >= 60
                  ? tokens.cautionColor
                  : tokens.highRiskColor;
              final bg = attempt.percent >= 80
                  ? tokens.safeContainer
                  : attempt.percent >= 60
                  ? tokens.cautionContainer
                  : tokens.highRiskContainer;
              final levelLabel =
                  '${attempt.difficultyName[0].toUpperCase()}${attempt.difficultyName.substring(1)}';

              return AppCard(
                padding: const EdgeInsets.all(AppSpacing.md + 2),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          '${attempt.percent}%',
                          style: textTheme.labelLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$levelLabel Quiz · ${attempt.score}/${attempt.totalQuestions}',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.formatRelative(attempt.completedAt),
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        attempt.isHighScore
                            ? 'PRO'
                            : attempt.percent >= 60
                            ? 'PASS'
                            : 'RETRY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: accent,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (i != history.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.achievement,
    required this.icon,
  });

  final LearningAchievement achievement;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = achievement.unlocked
        ? tokens.safeColor
        : colors.onSurfaceVariant;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      borderColor: achievement.unlocked
          ? tokens.safeColor.withValues(alpha: 0.40)
          : tokens.borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: achievement.unlocked
                      ? tokens.safeContainer
                      : tokens.surfaceElevated,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const Spacer(),
              Text(
                achievement.unlocked
                    ? 'UNLOCKED'
                    : '${achievement.currentProgress}/${achievement.targetProgress}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: accent,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(achievement.title, style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            achievement.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: achievement.progressRatio,
              minHeight: 5,
              backgroundColor: tokens.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(
                achievement.unlocked ? tokens.safeColor : colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
