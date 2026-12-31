import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/stat_metric_tile.dart';
import '../../../safety_guide/domain/entities/safety_tip.dart';
import '../../../scanner/domain/entities/job_scan_result.dart';

/// Returns a friendly time-of-day greeting for the dashboard hero.
String dashboardGreetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// Personalized hero welcome banner with live protection readiness indicator.
class DashboardWelcomeHero extends StatelessWidget {
  const DashboardWelcomeHero({
    super.key,
    required this.isWide,
    required this.displayName,
    required this.goals,
    required this.totalScans,
    required this.safeRate,
    required this.learningProgress,
    required this.onScanTap,
    required this.onGuideTap,
  });

  final bool isWide;
  final String displayName;
  final List<String> goals;
  final int totalScans;
  final double safeRate;
  final double learningProgress;
  final VoidCallback onScanTap;
  final VoidCallback onGuideTap;

  @override
  Widget build(BuildContext context) {
    final gradient = context.tokens.heroGradient;
    final now = DateTime.now();
    final greeting = dashboardGreetingFor(now);
    final goalSummary = goals.isEmpty
        ? 'Protecting your job search offline'
        : 'Focusing on ${goals.take(2).join(' & ')}${goals.length > 2 ? ' +${goals.length - 2}' : ''}';
    final readinessPercent = totalScans == 0
        ? (learningProgress * 100).round()
        : (((safeRate * 0.65) + (learningProgress * 0.35)) * 100).round();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            top: -32,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -52,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandAccent.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isWide ? 28 : 22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'PRIVATE ON-DEVICE ANALYSIS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              DateFormatter.formatShort(now),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      Text(
                        '$greeting, $displayName',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 28 : 23,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Text(
                          '$goalSummary. Verify every offer before sharing money, documents, or OTPs.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg + 2),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton.icon(
                            onPressed: onScanTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.brandNavy,
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            icon: const Icon(Icons.shield_rounded, size: 18),
                            label: const Text('Scan Offer'),
                          ),
                          OutlinedButton.icon(
                            onPressed: onGuideTap,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.36),
                              ),
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                            ),
                            icon: const Icon(Icons.menu_book_rounded, size: 18),
                            label: const Text('Safety Guide'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(width: AppSpacing.xxl),
                  _HeroReadinessRing(
                    percent: readinessPercent,
                    subtitle: '$totalScans scans',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroReadinessRing extends StatelessWidget {
  const _HeroReadinessRing({required this.percent, required this.subtitle});

  final int percent;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    return SizedBox(
      width: 120,
      height: 120,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped / 100),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _CircularProgressPainter(
              progress: value,
              activeColor: AppColors.brandAccent,
              trackColor: Colors.white.withValues(alpha: 0.16),
              strokeWidth: 9,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(value * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'READY',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.70),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Four-tile quick actions grid adapting between 2x2 mobile and 4-up wide rows.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    super.key,
    required this.onScanTap,
    required this.onHistoryTap,
    required this.onGuideTap,
    required this.onSettingsTap,
    this.onCheckerTap,
  });

  final VoidCallback onScanTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onGuideTap;
  final VoidCallback onSettingsTap;
  final ValueChanged<String>? onCheckerTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    final actions = [
      _QuickActionTile(
        icon: Icons.document_scanner_rounded,
        accent: colors.primary,
        title: 'Scan Offer',
        subtitle: 'Inspect message or URL',
        onTap: onScanTap,
      ),
      _QuickActionTile(
        icon: Icons.history_rounded,
        accent: colors.secondary,
        title: 'Scan History',
        subtitle: 'Review past reports',
        onTap: onHistoryTap,
      ),
      _QuickActionTile(
        icon: Icons.tips_and_updates_rounded,
        accent: tokens.cautionColor,
        title: 'Safety Guide',
        subtitle: 'Scam checklists & tips',
        onTap: onGuideTap,
      ),
      _QuickActionTile(
        icon: Icons.tune_rounded,
        accent: tokens.safeColor,
        title: 'Preferences',
        subtitle: 'Strict mode & theme',
        onTap: onSettingsTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'Quick Actions',
          subtitle: 'Jump straight into your core protection tools',
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final isFourColumns = constraints.maxWidth >= 680;
            const gap = AppSpacing.md;
            final columns = isFourColumns ? 4 : 2;
            final itemWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final action in actions)
                  SizedBox(width: itemWidth, child: action),
              ],
            );
          },
        ),
        if (onCheckerTap != null) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ActionChip(
                avatar: Icon(
                  Icons.payments_outlined,
                  size: 16,
                  color: tokens.highRiskColor,
                ),
                label: const Text('Payment Check'),
                onPressed: () => onCheckerTap!('payment'),
              ),
              ActionChip(
                avatar: Icon(
                  Icons.person_search_outlined,
                  size: 16,
                  color: colors.primary,
                ),
                label: const Text('Recruiter Check'),
                onPressed: () => onCheckerTap!('recruiter'),
              ),
              ActionChip(
                avatar: Icon(
                  Icons.trending_up_rounded,
                  size: 16,
                  color: tokens.cautionColor,
                ),
                label: const Text('Offer Check'),
                onPressed: () => onCheckerTap!('offer'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive learning progress card syncing live with SafetyGuideScreen.
class DashboardLearningProgressCard extends StatelessWidget {
  const DashboardLearningProgressCard({
    super.key,
    required this.tips,
    required this.completedIds,
    required this.onToggleTip,
    required this.onOpenGuide,
  });

  final List<SafetyTip> tips;
  final Set<String> completedIds;
  final ValueChanged<String> onToggleTip;
  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;

    final total = tips.length;
    final completed = tips.where((t) => completedIds.contains(t.id)).length;
    final progress = total == 0 ? 0.0 : completed / total;
    final allDone = total > 0 && completed == total;
    final accent = allDone ? tokens.safeColor : colors.primary;

    SafetyTip? nextTip;
    for (final tip in tips) {
      if (!completedIds.contains(tip.id)) {
        nextTip = tip;
        break;
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CustomPaint(
                      painter: _CircularProgressPainter(
                        progress: value,
                        activeColor: accent,
                        trackColor: tokens.surfaceElevated,
                        strokeWidth: 7,
                      ),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: textTheme.labelLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning Progress',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$completed of $total safety modules completed',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: tokens.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          Text(
            'Tap a module to mark it learned:',
            style: textTheme.labelSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final tip in tips)
                FilterChip(
                  avatar: Icon(
                    completedIds.contains(tip.id)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: completedIds.contains(tip.id)
                        ? tokens.safeColor
                        : colors.onSurfaceVariant,
                  ),
                  label: Text(tip.category),
                  selected: completedIds.contains(tip.id),
                  showCheckmark: false,
                  onSelected: (_) => onToggleTip(tip.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(color: tokens.borderColor),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                allDone ? Icons.emoji_events_rounded : Icons.play_arrow_rounded,
                size: 18,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  allDone
                      ? 'All scam defense modules mastered!'
                      : 'Up next: ${nextTip?.title ?? 'Safety Guide'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onOpenGuide,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                ),
                child: Text(allDone ? 'Review' : 'Open Guide'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Statistics section containing 4 KPI cards and a stacked risk distribution chart.
class DashboardStatsSection extends StatelessWidget {
  const DashboardStatsSection({
    super.key,
    required this.totalScans,
    required this.safeCount,
    required this.cautionCount,
    required this.highRiskCount,
    required this.flaggedCount,
    required this.totalRedFlags,
    required this.averageRiskScore,
    required this.strictDetection,
    required this.onScanTap,
  });

  final int totalScans;
  final int safeCount;
  final int cautionCount;
  final int highRiskCount;
  final int flaggedCount;
  final int totalRedFlags;
  final double averageRiskScore;
  final bool strictDetection;
  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    final avgRounded = averageRiskScore.round();
    final avgColor = totalScans == 0
        ? colors.primary
        : avgRounded >= 60
        ? tokens.highRiskColor
        : avgRounded >= 30
        ? tokens.cautionColor
        : tokens.safeColor;

    final metrics = [
      StatMetricTile(
        label: 'Total Scans',
        value: '$totalScans',
        subtitle: 'Analyzed locally',
        icon: Icons.radar_rounded,
        accentColor: colors.primary,
      ),
      StatMetricTile(
        label: 'Verified Safe',
        value: '$safeCount',
        subtitle: totalScans == 0
            ? 'Low risk signals'
            : '${((safeCount / totalScans) * 100).round()}% of scans',
        icon: Icons.verified_user_rounded,
        accentColor: tokens.safeColor,
      ),
      StatMetricTile(
        label: 'Flagged Offers',
        value: '$flaggedCount',
        subtitle: '$totalRedFlags red flags found',
        icon: Icons.warning_amber_rounded,
        accentColor: tokens.cautionColor,
      ),
      StatMetricTile(
        label: 'Avg. Risk Score',
        value: totalScans == 0 ? '—' : '$avgRounded',
        subtitle: totalScans == 0 ? '0–100 scale' : 'Out of 100',
        icon: Icons.analytics_outlined,
        accentColor: avgColor,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'Statistics & Insights',
          subtitle: 'Live breakdown of your on-device scan history',
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final isFourColumns = constraints.maxWidth >= 680;
            const gap = AppSpacing.md;
            final columns = isFourColumns ? 4 : 2;
            final tileWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final tile in metrics)
                  SizedBox(width: tileWidth, child: tile),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Risk Distribution',
                      style: textTheme.titleSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (strictDetection
                              ? tokens.safeColor
                              : colors.primary)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      strictDetection ? 'Strict Mode On' : 'Standard Mode',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: strictDetection
                            ? tokens.safeColor
                            : colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (totalScans == 0)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Scan your first job message to populate safe, caution, and high-risk analytics.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    TextButton(
                      onPressed: onScanTap,
                      child: const Text('Scan now'),
                    ),
                  ],
                )
              else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        if (safeCount > 0)
                          Expanded(
                            flex: safeCount,
                            child: Container(color: tokens.safeColor),
                          ),
                        if (cautionCount > 0)
                          Expanded(
                            flex: cautionCount,
                            child: Container(color: tokens.cautionColor),
                          ),
                        if (highRiskCount > 0)
                          Expanded(
                            flex: highRiskCount,
                            child: Container(color: tokens.highRiskColor),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _DistributionLegend(
                      color: tokens.safeColor,
                      label: 'Safe',
                      count: safeCount,
                      total: totalScans,
                    ),
                    _DistributionLegend(
                      color: tokens.cautionColor,
                      label: 'Caution',
                      count: cautionCount,
                      total: totalScans,
                    ),
                    _DistributionLegend(
                      color: tokens.highRiskColor,
                      label: 'High Risk',
                      count: highRiskCount,
                      total: totalScans,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DistributionLegend extends StatelessWidget {
  const _DistributionLegend({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  final Color color;
  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : ((count / total) * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count ($pct%)',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    );
  }
}

/// Unified recent activity feed displaying scans, learned guides, and onboarding milestones.
class DashboardRecentActivities extends StatelessWidget {
  const DashboardRecentActivities({
    super.key,
    required this.recentScans,
    required this.completedTips,
    required this.hasCompletedOnboarding,
    required this.hasSkippedOnboarding,
    required this.onScanResultTap,
    required this.onViewAllScans,
    required this.onStartScan,
  });

  final List<JobScanResult> recentScans;
  final List<SafetyTip> completedTips;
  final bool hasCompletedOnboarding;
  final bool hasSkippedOnboarding;
  final ValueChanged<JobScanResult> onScanResultTap;
  final VoidCallback onViewAllScans;
  final VoidCallback onStartScan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    final entries = <Widget>[];

    for (final scan in recentScans.take(3)) {
      final levelColor = RiskScoreHelper.colorOf(context, scan.riskLevel);
      final levelBg = RiskScoreHelper.containerColorOf(context, scan.riskLevel);
      entries.add(
        _ActivityRow(
          icon: scan.isFlagged
              ? Icons.gpp_maybe_rounded
              : Icons.verified_user_rounded,
          accent: levelColor,
          background: levelBg,
          title: 'Scanned ${scan.jobTitle}',
          subtitle:
              '${scan.companyName} · Score ${scan.riskScore}/100 · ${scan.redFlags.length} flag${scan.redFlags.length == 1 ? '' : 's'}',
          trailing: DateFormatter.formatRelative(scan.scannedAt),
          onTap: () => onScanResultTap(scan),
        ),
      );
    }

    for (final tip in completedTips.take(2)) {
      entries.add(
        _ActivityRow(
          icon: Icons.school_rounded,
          accent: tokens.safeColor,
          background: tokens.safeContainer,
          title: 'Completed ${tip.category} module',
          subtitle: tip.title,
          trailing: 'Learned',
        ),
      );
    }

    if (hasCompletedOnboarding) {
      entries.add(
        _ActivityRow(
          icon: hasSkippedOnboarding
              ? Icons.fast_forward_rounded
              : Icons.rocket_launch_rounded,
          accent: colors.primary,
          background: colors.primaryContainer,
          title: hasSkippedOnboarding
              ? 'Skipped interactive onboarding'
              : 'Completed interactive onboarding',
          subtitle: 'Replay anytime from Settings',
          trailing: 'Setup',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: 'Recent Activities',
          subtitle: 'Your latest scans, lessons, and milestones',
          actionLabel: recentScans.isNotEmpty ? 'View all' : null,
          onAction: recentScans.isNotEmpty ? onViewAllScans : null,
        ),
        const SizedBox(height: AppSpacing.md),
        if (entries.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: tokens.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timeline_rounded,
                    size: 28,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('No activity yet', style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Scan a job offer or complete a safety guide module to see your timeline update live.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: onStartScan,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  icon: const Icon(Icons.shield_rounded, size: 18),
                  label: const Text('Run First Scan'),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  entries[i],
                  if (i != entries.length - 1)
                    Divider(
                      indent: 64,
                      color: tokens.borderColor,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.accent,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color background;
  final String title;
  final String subtitle;
  final String trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trailing,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  _CircularProgressPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
