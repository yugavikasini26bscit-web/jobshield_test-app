import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/safety_guide/presentation/screens/safety_guide_screen.dart';
import '../../features/safety_guide/presentation/screens/settings_screen.dart';
import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../../features/scanner/presentation/screens/scan_history_screen.dart';
import '../../features/scanner/presentation/screens/scan_job_screen.dart';
import '../../features/scanner/presentation/screens/scan_result_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'app_routes.dart';

/// Builds the application's [GoRouter] with smooth transitions and stateful tab navigation.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static CustomTransitionPage<void> _fadeSlidePage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 520),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static GoRouter createRouter({
    String initialLocation = AppRoutes.splash,
    Duration splashDelay = const Duration(milliseconds: 2400),
  }) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: SplashScreen(navigationDelay: splashDelay),
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const OnboardingScreen(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return AppShellScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const DashboardScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.scan,
                  builder: (context, state) => const ScanJobScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.history,
                  builder: (context, state) => const ScanHistoryScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.guide,
                  builder: (context, state) => const SafetyGuideScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.scanResult,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final extra = state.extra;
            return _fadeSlidePage(
              state: state,
              child: ScanResultScreen(
                scanId: id,
                initialResult: extra is JobScanResult ? extra : null,
              ),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.settings,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const SettingsScreen(),
          ),
        ),
      ],
    );
  }
}
