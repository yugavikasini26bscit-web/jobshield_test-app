import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/stat_metric_tile.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../../../scanner/presentation/providers/scan_controller.dart';
import '../../../scanner/presentation/widgets/scan_history_card.dart';

/// Responsive overview dashboard with modern hero banner, KPI metrics, and recent scans.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scanController = context.watch<ScanController>();
    final settings = context.watch<SettingsController>();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = AppBreakpoints.isWide(context);
    final recentScans = scanController.recentScans;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isWide) ...[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: tokens.heroGradient),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Text(AppConstants.appName, style: textTheme.titleLarge),
            ] else
              Text('Security Overview', style: textTheme.titleLarge),
          ],
        ),
        actions: [
          if (!isWide) ...[
            IconButton(
              tooltip: isDark
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              onPressed: () => settings.setThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              ),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () => context.push(AppRoutes.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroBanner(
                  isWide: isWide,
                  totalScans: scanController.totalScans,
                  onScanTap: () => context.go(AppRoutes.scan),
                  onGuideTap: () => context.go(AppRoutes.guide),
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final metrics = [
                      StatMetricTile(
                        label: 'Total Scans',
                        value: '${scanController.totalScans}',
                        subtitle: 'Analyzed locally',
                        icon: Icons.radar_rounded,
                        accentColor: colors.primary,
                      ),
                      StatMetricTile(
                        label: 'Flagged Offers',
                        value: '${scanController.flaggedCount}',
                        subtitle: 'Caution & high risk',
                        icon: Icons.warning_amber_rounded,
                        accentColor: tokens.cautionColor,
                      ),
                      StatMetricTile(
                        label: 'Verified Safe',
                        value: '${scanController.safeCount}',
                        subtitle: 'Low risk signals',
                        icon: Icons.verified_user_rounded,
                        accentColor: tokens.safeColor,
                      ),
                    ];
                    if (constraints.maxWidth < 360) {
                      return Column(
                        children: [
                          for (var i = 0; i < metrics.length; i++) ...[
                            metrics[i],
                            if (i != metrics.length - 1)
                              const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        for (var i = 0; i < metrics.length; i++) ...[
                          Expanded(child: metrics[i]),
                          if (i != metrics.length - 1)
                            const SizedBox(width: AppSpacing.md),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _RecentScansSection(
                          recentScans: recentScans,
                          onViewAll: () => context.go(AppRoutes.history),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        flex: 2,
                        child: _QuickActionsSection(
                          isVertical: true,
                          onScanTap: () => context.go(AppRoutes.scan),
                          onGuideTap: () => context.go(AppRoutes.guide),
                        ),
                      ),
                    ],
                  )
                else ...[
                  _QuickActionsSection(
                    isVertical: false,
                    onScanTap: () => context.go(AppRoutes.scan),
                    onGuideTap: () => context.go(AppRoutes.guide),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _RecentScansSection(
                    recentScans: recentScans,
                    onViewAll: () => context.go(AppRoutes.history),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.isWide,
    required this.totalScans,
    required this.onScanTap,
    required this.onGuideTap,
  });

  final bool isWide;
  final int totalScans;
  final VoidCallback onScanTap;
  final VoidCallback onGuideTap;

  @override
  Widget build(BuildContext context) {
    final gradient = context.tokens.heroGradient;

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
            right: -28,
            top: -28,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: 26,
            bottom: -44,
            child: Container(
              width: 120,
              height: 120,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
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
                                letterSpacing: 0.7,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      Text(
                        'Verify every job offer\nbefore you share details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isWide ? 27 : 23,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Text(
                          'Catch upfront fee scams, suspicious domains, and phishing interviews in seconds with zero cloud upload.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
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
                              minimumSize: const Size(0, 46),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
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
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              minimumSize: const Size(0, 46),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            icon: const Icon(
                              Icons.menu_book_rounded,
                              size: 18,
                            ),
                            label: const Text('Safety Tips'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(width: AppSpacing.xxl),
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 38,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$totalScans scans',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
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

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({
    required this.isVertical,
    required this.onScanTap,
    required this.onGuideTap,
  });

  final bool isVertical;
  final VoidCallback onScanTap;
  final VoidCallback onGuideTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = [
      _QuickActionCard(
        icon: Icons.document_scanner_rounded,
        accent: colors.primary,
        title: 'Analyze Message',
        subtitle: 'Paste email, SMS, or job post',
        onTap: onScanTap,
      ),
      _QuickActionCard(
        icon: Icons.tips_and_updates_rounded,
        accent: colors.secondary,
        title: 'Red Flag Checklist',
        subtitle: 'Learn common scam patterns',
        onTap: onGuideTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Quick Actions'),
        const SizedBox(height: AppSpacing.md),
        if (isVertical) ...[
          items[0],
          const SizedBox(height: AppSpacing.md),
          items[1],
        ] else
          Row(
            children: [
              Expanded(child: items[0]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: items[1]),
            ],
          ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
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

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: textTheme.titleSmall),
          const SizedBox(height: 3),
          Text(subtitle, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _RecentScansSection extends StatelessWidget {
  const _RecentScansSection({
    required this.recentScans,
    required this.onViewAll,
  });

  final List<dynamic> recentScans;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: 'Recent Scans',
          subtitle: recentScans.isEmpty
              ? 'Your latest risk assessments appear here'
              : 'Tap any report to inspect red flags',
          actionLabel: recentScans.isNotEmpty ? 'View all' : null,
          onAction: recentScans.isNotEmpty ? onViewAll : null,
        ),
        const SizedBox(height: AppSpacing.md),
        if (recentScans.isEmpty)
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
                    color: context.tokens.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 28,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('No scans yet', style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Run your first job offer check to see instant risk insights and flagged tactics.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < recentScans.length; i++) ...[
            ScanHistoryCard(
              result: recentScans[i],
              onTap: () => context.push(
                AppRoutes.scanResultPath(recentScans[i].id),
                extra: recentScans[i],
              ),
            ),
            if (i != recentScans.length - 1)
              const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}
