import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/stat_metric_tile.dart';
import '../../../scanner/presentation/providers/scan_controller.dart';
import '../../../scanner/presentation/widgets/scan_history_card.dart';

/// Main overview screen displaying JobShield metrics, quick actions, and recent scans.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scanController = context.watch<ScanController>();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final recentScans = scanController.recentScans;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.shield_rounded, color: colors.primary, size: 24),
            const SizedBox(width: AppSpacing.sm),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _HeroBanner(onScanTap: () => context.go(AppRoutes.scan)),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: StatMetricTile(
                    label: 'Total Scans',
                    value: '${scanController.totalScans}',
                    icon: Icons.analytics_outlined,
                    accentColor: AppColors.brandPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatMetricTile(
                    label: 'Flagged',
                    value: '${scanController.flaggedCount}',
                    icon: Icons.warning_amber_rounded,
                    accentColor: AppColors.caution,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatMetricTile(
                    label: 'Safe',
                    value: '${scanController.safeCount}',
                    icon: Icons.verified_user_outlined,
                    accentColor: AppColors.safe,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppSectionHeader(
              title: 'Quick Actions',
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.document_scanner_outlined,
                    title: 'Check Offer',
                    subtitle: 'Paste job text',
                    onTap: () => context.go(AppRoutes.scan),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.menu_book_outlined,
                    title: 'Safety Guide',
                    subtitle: 'Spot red flags',
                    onTap: () => context.go(AppRoutes.guide),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppSectionHeader(
              title: 'Recent Scans',
              actionLabel: recentScans.isNotEmpty ? 'View all' : null,
              onAction: recentScans.isNotEmpty
                  ? () => context.go(AppRoutes.history)
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            if (recentScans.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 36,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No scans yet',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Run your first job offer check to see risk insights here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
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
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onScanTap});

  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandNavy, AppColors.brandPrimary, AppColors.brandSecondary],
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: const Text(
              'OFFLINE RISK ANALYZER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Verify any job offer before you apply',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Detect upfront fee requests, suspicious email domains, and high-pressure phishing tactics locally.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onScanTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.brandNavy,
              minimumSize: const Size(0, 46),
            ),
            icon: const Icon(Icons.shield_rounded, size: 18),
            label: const Text('Scan Job Offer'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 24),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
