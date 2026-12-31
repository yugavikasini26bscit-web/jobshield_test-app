import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/job_shield_logo.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../safety_guide/data/repositories/safety_guide_repository.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../../../scanner/presentation/providers/scan_controller.dart';
import '../widgets/dashboard_widgets.dart';

/// Responsive overview dashboard presenting a personalized welcome message,
/// quick actions, safety learning progress, scan statistics, and recent activity.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scanController = context.watch<ScanController>();
    final settings = context.watch<SettingsController>();
    final user = context.watch<AuthController>().currentUser;
    final tips = context.read<SafetyGuideRepository>().getTips();
    final completedTips = tips
        .where((tip) => settings.isSafetyTipCompleted(tip.id))
        .toList();

    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = AppBreakpoints.isWide(context);
    final displayName = user?.firstName ?? 'Job Seeker';

    final welcomeHero = DashboardWelcomeHero(
      isWide: isWide,
      displayName: displayName,
      goals: settings.onboardingGoals,
      totalScans: scanController.totalScans,
      safeRate: scanController.safeRate,
      learningProgress: settings.safetyLearningProgress(tips.length),
      onScanTap: () => context.go(AppRoutes.scan),
      onGuideTap: () => context.go(AppRoutes.guide),
    );

    final quickActions = DashboardQuickActions(
      onScanTap: () => context.go(AppRoutes.scan),
      onHistoryTap: () => context.go(AppRoutes.history),
      onGuideTap: () => context.go(AppRoutes.guide),
      onSettingsTap: () => context.push(AppRoutes.settings),
      onCheckerTap: (tab) => context.push(AppRoutes.checkerPath(tab)),
    );

    final learningProgress = DashboardLearningProgressCard(
      tips: tips,
      completedIds: settings.completedSafetyTipIds,
      onToggleTip: settings.toggleSafetyTipCompleted,
      onOpenGuide: () => context.go(AppRoutes.guide),
    );

    final statsSection = DashboardStatsSection(
      totalScans: scanController.totalScans,
      safeCount: scanController.safeCount,
      cautionCount: scanController.cautionCount,
      highRiskCount: scanController.highRiskCount,
      flaggedCount: scanController.flaggedCount,
      totalRedFlags: scanController.totalRedFlags,
      averageRiskScore: scanController.averageRiskScore,
      strictDetection: settings.strictDetection,
      onScanTap: () => context.go(AppRoutes.scan),
    );

    final recentActivities = DashboardRecentActivities(
      recentScans: scanController.recentScans,
      completedTips: completedTips,
      hasCompletedOnboarding: settings.hasCompletedOnboarding,
      hasSkippedOnboarding: settings.hasSkippedOnboarding,
      onScanResultTap: (result) => context.push(
        AppRoutes.scanResultPath(result.id),
        extra: result,
      ),
      onViewAllScans: () => context.go(AppRoutes.history),
      onStartScan: () => context.go(AppRoutes.scan),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isWide) ...[
              const JobShieldLogo(size: 34, showShadow: false),
              const SizedBox(width: AppSpacing.sm + 2),
              Text(AppConstants.appName, style: textTheme.titleLarge),
            ] else
              Text('Security Overview', style: textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search lessons, laws & indicators',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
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
                welcomeHero,
                const SizedBox(height: AppSpacing.xxl),
                quickActions,
                const SizedBox(height: AppSpacing.xxl),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            statsSection,
                            const SizedBox(height: AppSpacing.xxl),
                            recentActivities,
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        flex: 2,
                        child: learningProgress,
                      ),
                    ],
                  )
                else ...[
                  learningProgress,
                  const SizedBox(height: AppSpacing.xxl),
                  statsSection,
                  const SizedBox(height: AppSpacing.xxl),
                  recentActivities,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
