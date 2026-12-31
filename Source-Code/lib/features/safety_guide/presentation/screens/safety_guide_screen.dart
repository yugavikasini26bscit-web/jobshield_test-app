import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../data/repositories/safety_guide_repository.dart';
import '../../domain/entities/safety_tip.dart';
import '../providers/settings_controller.dart';

/// Responsive safety guide presenting practical checklists against job scams.
class SafetyGuideScreen extends StatelessWidget {
  const SafetyGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<SafetyGuideRepository>();
    final settings = context.watch<SettingsController>();
    final tips = repository.getTips();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppBreakpoints.isWide(context);
    final completedCount = settings.completedSafetyTipCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guide'),
        actions: [
          IconButton(
            tooltip: 'Search lessons, laws & indicators',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
          if (!isWide)
            IconButton(
              tooltip: 'Settings',
              onPressed: () => context.push(AppRoutes.settings),
              icon: const Icon(Icons.settings_outlined),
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
                AppCard(
                  color: colors.secondaryContainer.withValues(alpha: 0.45),
                  borderColor: colors.secondary.withValues(alpha: 0.25),
                  showShadow: false,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.secondary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.shield_moon_outlined,
                          color: colors.secondary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'If an offer asks for money, OTPs, or instant off-platform hiring, pause and verify directly with the company.',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$completedCount of ${tips.length} modules marked learned',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  onTap: () => context.push(AppRoutes.learn),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  borderColor: colors.secondary.withValues(alpha: 0.28),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          color: colors.secondary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Categorized Learning Modules',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '4 structured modules · 12 bite-sized lessons with illustrations',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  onTap: () => context.push(AppRoutes.quiz),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  borderColor: colors.primary.withValues(alpha: 0.25),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.quiz_rounded,
                          color: colors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scam Defense Quiz',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Easy, Medium & Hard levels with instant explanations',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  onTap: () => context.push(AppRoutes.progress),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  borderColor: colors.secondary.withValues(alpha: 0.25),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.emoji_events_rounded,
                          color: colors.secondary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saved Lessons & Achievements',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Bookmarks, completed topics, quiz history & badges',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  onTap: () => context.push(AppRoutes.legalAwareness),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  borderColor: colors.primary.withValues(alpha: 0.25),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.balance_rounded,
                          color: colors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Legal Awareness & Reporting (India)',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'BNS 2023, IT Act 2000, Helpline 1930 & cybercrime.gov.in steps',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (isWide)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = AppSpacing.md;
                      final cardWidth = (constraints.maxWidth - spacing) / 2;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final tip in tips)
                            SizedBox(
                              width: cardWidth,
                              child: _SafetyTipCard(
                                tip: tip,
                                alwaysExpanded: true,
                                isCompleted: settings.isSafetyTipCompleted(
                                  tip.id,
                                ),
                                onToggleCompleted: () =>
                                    settings.toggleSafetyTipCompleted(tip.id),
                              ),
                            ),
                        ],
                      );
                    },
                  )
                else
                  for (var i = 0; i < tips.length; i++) ...[
                    _SafetyTipCard(
                      tip: tips[i],
                      initiallyExpanded: i == 0,
                      isCompleted: settings.isSafetyTipCompleted(tips[i].id),
                      onToggleCompleted: () =>
                          settings.toggleSafetyTipCompleted(tips[i].id),
                    ),
                    if (i != tips.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SafetyTipCard extends StatelessWidget {
  const _SafetyTipCard({
    required this.tip,
    required this.isCompleted,
    required this.onToggleCompleted,
    this.initiallyExpanded = false,
    this.alwaysExpanded = false,
  });

  final SafetyTip tip;
  final bool isCompleted;
  final VoidCallback onToggleCompleted;
  final bool initiallyExpanded;
  final bool alwaysExpanded;

  IconData _iconFor(String id) => switch (id) {
    'verify_employer' => Icons.domain_verification_rounded,
    'never_pay_fees' => Icons.money_off_rounded,
    'protect_identity' => Icons.lock_person_rounded,
    'watch_interview_flow' => Icons.record_voice_over_rounded,
    _ => Icons.shield_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;

    final checklistWidgets = [
      Text(
        tip.summary,
        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
      ),
      const SizedBox(height: AppSpacing.md),
      for (final item in tip.checklist)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: colors.secondary,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(item, style: textTheme.bodySmall),
              ),
            ],
          ),
        ),
      const SizedBox(height: AppSpacing.xs),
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
          label: Text(isCompleted ? 'Learned' : 'Mark as learned'),
          selected: isCompleted,
          showCheckmark: false,
          onSelected: (_) => onToggleCompleted(),
        ),
      ),
    ];

    final badge = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(_iconFor(tip.id), color: colors.primary, size: 20),
    );

    if (alwaysExpanded) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                badge,
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.category.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(tip.title, style: textTheme.titleSmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...checklistWidgets,
          ],
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: badge,
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        title: Text(tip.title, style: textTheme.titleSmall),
        subtitle: Text(
          tip.category.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(color: colors.primary),
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: checklistWidgets,
          ),
        ],
      ),
    );
  }
}
