import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../safety_guide/data/repositories/learning_modules_repository.dart';
import '../../../safety_guide/domain/entities/learning_module.dart';
import '../providers/settings_controller.dart';
import '../widgets/learning_illustrations.dart';

/// Organized hub presenting categorized learning modules with educational
/// illustrations, category filtering, and live lesson completion progress.
class LearningModulesScreen extends StatefulWidget {
  const LearningModulesScreen({super.key});

  @override
  State<LearningModulesScreen> createState() => _LearningModulesScreenState();
}

class _LearningModulesScreenState extends State<LearningModulesScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final repo = context.read<LearningModulesRepository>();
    final settings = context.watch<SettingsController>();
    final modules = repo.getModules();
    final categories = ['All', ...modules.map((m) => m.category)];
    final filteredModules = _selectedCategory == 'All'
        ? modules
        : modules.where((m) => m.category == _selectedCategory).toList();

    final totalLessons = repo.totalLessons;
    final allLessonIds = [
      for (final m in modules) ...m.lessonIds,
    ];
    final completedLessons = settings.completedLessonsIn(allLessonIds);
    final overallProgress =
        totalLessons == 0 ? 0.0 : completedLessons / totalLessons;
    final masteredModules = modules
        .where((m) => settings.completedLessonsIn(m.lessonIds) == m.lessons.length)
        .length;

    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppBreakpoints.isWide(context);

    final progressBanner = Container(
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tokens.heroGradient,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: tokens.heroGradient.first.withValues(alpha: 0.24),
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
                      'JobShield Academy',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Scam Defense Modules',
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
                  borderRadius: BorderRadius.circular(AppRadii.pill),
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
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(
            '$completedLessons of $totalLessons lessons completed · $masteredModules of ${modules.length} modules mastered',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Modules'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.progress),
            icon: const Icon(Icons.emoji_events_outlined, size: 18),
            label: const Text('Progress'),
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
                progressBanner,
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final category in categories)
                      ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useGrid = constraints.maxWidth >= 680;
                    const gap = AppSpacing.md;
                    final cardWidth = useGrid
                        ? (constraints.maxWidth - gap) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final module in filteredModules)
                          SizedBox(
                            width: cardWidth,
                            child: _ModuleCard(
                              module: module,
                              completedCount: settings.completedLessonsIn(
                                module.lessonIds,
                              ),
                              onOpen: () => context.push(
                                AppRoutes.moduleDetailPath(module.id),
                              ),
                              accentColor: switch (module.category) {
                                'Verification' => colors.primary,
                                'Payments' => tokens.highRiskColor,
                                'Privacy' => tokens.safeColor,
                                _ => tokens.cautionColor,
                              },
                              textTheme: textTheme,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.completedCount,
    required this.onOpen,
    required this.accentColor,
    required this.textTheme,
  });

  final LearningModule module;
  final int completedCount;
  final VoidCallback onOpen;
  final Color accentColor;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final total = module.lessons.length;
    final progress = total == 0 ? 0.0 : completedCount / total;
    final isDone = total > 0 && completedCount == total;
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final actionLabel = isDone
        ? 'Review Module'
        : completedCount > 0
        ? 'Continue'
        : 'Start Module';

    return AppCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LearningModuleIllustration(moduleId: module.id, height: 108),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  module.category.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(
                '${module.difficulty} · ${module.totalMinutes} min',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(module.title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            module.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$completedCount / $total lessons completed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: isDone ? tokens.safeColor : colors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: textTheme.labelSmall?.copyWith(
                  color: isDone ? tokens.safeColor : accentColor,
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
              minHeight: 6,
              backgroundColor: tokens.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDone ? tokens.safeColor : accentColor,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpen,
              icon: Icon(
                isDone ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
                size: 17,
              ),
              label: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
