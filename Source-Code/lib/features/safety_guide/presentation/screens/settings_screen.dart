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
import '../../../../core/widgets/job_shield_logo.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../scanner/presentation/providers/scan_controller.dart';
import '../providers/settings_controller.dart';

/// Responsive settings screen with consistent theme controls and local data options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final scans = context.watch<ScanController>();
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user != null) ...[
                  const AppSectionHeader(title: 'Account'),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: colors.primaryContainer,
                          child: Text(
                            user.initials,
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.fullName, style: textTheme.titleSmall),
                              const SizedBox(height: 2),
                              Text(user.email, style: textTheme.bodySmall),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Sign out?'),
                                content: const Text(
                                  'You will need your email and password to sign back in.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: const Text('Sign out'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && context.mounted) {
                              await auth.logout();
                              if (context.mounted) context.go(AppRoutes.login);
                            }
                          },
                          icon: Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: tokens.highRiskColor,
                          ),
                          label: Text(
                            'Sign out',
                            style: TextStyle(
                              color: tokens.highRiskColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
                const AppSectionHeader(
                  title: 'Appearance',
                  subtitle: 'Applies consistently across every screen',
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, color: colors.primary),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Text('Theme Mode', style: textTheme.titleSmall),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(
                                Icons.brightness_auto_rounded,
                                size: 17,
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined, size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined, size: 17),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            settings.setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const AppSectionHeader(
                  title: 'Detection Engine',
                  subtitle: 'Fine-tune how strictly offers are evaluated',
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    secondary: Icon(Icons.tune_rounded, color: colors.primary),
                    title: Text(
                      'Strict detection mode',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Applies higher scrutiny to personal email domains and brief listings.',
                      style: textTheme.bodySmall,
                    ),
                    value: settings.strictDetection,
                    onChanged: settings.setStrictDetection,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const AppSectionHeader(title: 'Local Storage'),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tokens.highRiskContainer,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.delete_sweep_outlined,
                        color: tokens.highRiskColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Clear saved scan history',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${scans.totalScans} scan(s) stored on device',
                      style: textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: scans.totalScans == 0
                        ? null
                        : () async {
                            await scans.clearAllScans();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Scan history cleared.'),
                                ),
                              );
                            }
                          },
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const AppSectionHeader(title: 'About'),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tokens.surfaceElevated,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.play_circle_outline_rounded,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Replay intro & onboarding',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      settings.hasCompletedOnboarding
                          ? settings.hasSkippedOnboarding
                              ? 'Skipped previously · Tap to view the full guide'
                              : 'Completed · View the animated intro & guide again'
                          : 'View the animated splash screen and guide again',
                      style: textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      await settings.resetOnboarding();
                      if (context.mounted) {
                        context.go(AppRoutes.splash);
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      const JobShieldLogo(size: 46, showShadow: false),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppConstants.appName} v${AppConstants.appVersion}',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppConstants.appTagline,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
