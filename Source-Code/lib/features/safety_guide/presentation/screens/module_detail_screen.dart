import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../data/repositories/learning_modules_repository.dart';
import '../../domain/entities/learning_module.dart';
import '../providers/settings_controller.dart';
import '../widgets/learning_illustrations.dart';

/// Organized lesson reader screen for a single learning module with live
/// per-lesson completion tracking synced to the parent module and Dashboard.
class ModuleDetailScreen extends StatelessWidget {
  const ModuleDetailScreen({
    super.key,
    required this.moduleId,
  });

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<LearningModulesRepository>();
    final settings = context.watch<SettingsController>();
    final modules = repo.getModules();
    final module = repo.findById(moduleId);

    if (module == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Learning Module')),
        body: AppEmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Module not found',
          message: 'This learning module could not be loaded.',
          actionLabel: 'Back',
          onAction: () => context.pop(),
        ),
      );
    }

    final currentIndex = modules.indexWhere((m) => m.id == module.id);
    final nextModule = currentIndex >= 0 && currentIndex < modules.length - 1
        ? modules[currentIndex + 1]
        : null;

    final completedCount = settings.completedLessonsIn(module.lessonIds);
    final progress = settings.lessonProgressFor(module.lessonIds);
    final allDone = completedCount == module.lessons.length;

    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final accent = allDone ? tokens.safeColor : colors.primary;

    return Scaffold(
      appBar: AppBar(title: Text(module.category)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            maxWidth: 780,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LearningModuleIllustration(
                        moduleId: module.id,
                        height: 124,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              module.category.toUpperCase(),
                              style: TextStyle(
                                color: accent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Text(
                            '${module.difficulty} · ${module.totalMinutes} min read',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(module.title, style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        module.description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$completedCount of ${module.lessons.length} lessons completed',
                              style: textTheme.labelMedium?.copyWith(
                                color: allDone ? tokens.safeColor : null,
                              ),
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: textTheme.labelMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: tokens.surfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                for (var i = 0; i < module.lessons.length; i++) ...[
                  _LessonCard(
                    lesson: module.lessons[i],
                    totalLessons: module.lessons.length,
                    isCompleted: settings.isLessonCompleted(
                      module.lessons[i].id,
                    ),
                    isSaved: settings.isLessonSaved(module.lessons[i].id),
                    onToggleSave: () =>
                        settings.toggleLessonSaved(module.lessons[i].id),
                    onToggleComplete: () => settings.toggleLessonCompleted(
                      module.lessons[i].id,
                      moduleId: module.id,
                      moduleLessonIds: module.lessonIds,
                    ),
                  ),
                  if (i != module.lessons.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (nextModule != null)
                  FilledButton.icon(
                    onPressed: () => context.pushReplacement(
                      AppRoutes.moduleDetailPath(nextModule.id),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text('Next: ${nextModule.category}'),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Back to All Modules'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.totalLessons,
    required this.isCompleted,
    required this.isSaved,
    required this.onToggleSave,
    required this.onToggleComplete,
  });

  final LearningLesson lesson;
  final int totalLessons;
  final bool isCompleted;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onToggleComplete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: isCompleted
          ? tokens.safeColor.withValues(alpha: 0.40)
          : tokens.borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? tokens.safeColor
                      : colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Colors.white,
                        )
                      : Text(
                          '${lesson.order}',
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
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
                      'LESSON ${lesson.order} OF $totalLessons · ${lesson.durationMinutes} MIN',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(lesson.title, style: textTheme.titleSmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Save lesson',
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            lesson.summary,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              height: 1.46,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: tokens.highRiskContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RED FLAG EXAMPLE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: tokens.highRiskColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  lesson.redFlagExample,
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: tokens.safeContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAFE PRACTICE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: tokens.safeColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  lesson.safePractice,
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: FilterChip(
              avatar: Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 16,
                color: isCompleted ? tokens.safeColor : colors.onSurfaceVariant,
              ),
              label: Text(
                isCompleted ? 'Lesson Completed' : 'Mark Lesson Complete',
              ),
              selected: isCompleted,
              showCheckmark: false,
              onSelected: (_) => onToggleComplete(),
            ),
          ),
        ],
      ),
    );
  }
}
