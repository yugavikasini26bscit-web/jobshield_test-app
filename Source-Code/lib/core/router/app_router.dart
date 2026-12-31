import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/safety_guide/presentation/screens/global_search_screen.dart';
import '../../features/safety_guide/presentation/screens/learning_modules_screen.dart';
import '../../features/safety_guide/presentation/screens/learning_progress_screen.dart';
import '../../features/safety_guide/presentation/screens/legal_awareness_screen.dart';
import '../../features/safety_guide/presentation/screens/module_detail_screen.dart';
import '../../features/safety_guide/presentation/screens/quiz_screen.dart';
import '../../features/safety_guide/presentation/screens/safety_guide_screen.dart';
import '../../features/safety_guide/presentation/screens/settings_screen.dart';
import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../../features/scanner/domain/usecases/specialized_scam_checker.dart';
import '../../features/scanner/presentation/screens/scam_checker_screen.dart';
import '../../features/scanner/presentation/screens/scan_history_screen.dart';
import '../../features/scanner/presentation/screens/scan_job_screen.dart';
import '../../features/scanner/presentation/screens/scan_result_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'app_routes.dart';

/// Builds the application's [GoRouter] with smooth transitions, auth guards,
/// and stateful bottom/rail tab navigation.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static const Set<String> _publicRoutes = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.register,
  };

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
    required AuthController authController,
    String initialLocation = AppRoutes.splash,
    Duration splashDelay = const Duration(milliseconds: 2400),
    bool enforceAuthGuard = true,
  }) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      refreshListenable: authController,
      redirect: enforceAuthGuard
          ? (context, state) {
              final location = state.matchedLocation;
              final isAuthenticated = authController.isAuthenticated;
              final isPublic = _publicRoutes.contains(location);

              if (!isAuthenticated && !isPublic) {
                return AppRoutes.login;
              }
              if (isAuthenticated &&
                  (location == AppRoutes.login ||
                      location == AppRoutes.register)) {
                return AppRoutes.home;
              }
              return null;
            }
          : null,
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
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const LoginScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const RegisterScreen(),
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
          path: AppRoutes.checker,
          pageBuilder: (context, state) {
            final tab = state.uri.queryParameters['tab'];
            final initial = switch (tab) {
              'recruiter' => CheckerCategory.recruiter,
              'offer' => CheckerCategory.offer,
              _ => CheckerCategory.payment,
            };
            return _fadeSlidePage(
              state: state,
              child: ScamCheckerScreen(initialCategory: initial),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.learn,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const LearningModulesScreen(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.moduleDetail,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return _fadeSlidePage(
              state: state,
              child: ModuleDetailScreen(moduleId: id),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.quiz,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const QuizScreen(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.progress,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const LearningProgressScreen(),
          ),
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.search,
          pageBuilder: (context, state) {
            final q = state.uri.queryParameters['q'] ?? '';
            return _fadeSlidePage(
              state: state,
              child: GlobalSearchScreen(initialQuery: q),
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.legalAwareness,
          pageBuilder: (context, state) => _fadeSlidePage(
            state: state,
            child: const LegalAwarenessScreen(),
          ),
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
