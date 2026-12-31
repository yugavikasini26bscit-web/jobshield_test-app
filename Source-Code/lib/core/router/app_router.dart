import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/safety_guide/presentation/screens/safety_guide_screen.dart';
import '../../features/safety_guide/presentation/screens/settings_screen.dart';
import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../../features/scanner/presentation/screens/scan_history_screen.dart';
import '../../features/scanner/presentation/screens/scan_job_screen.dart';
import '../../features/scanner/presentation/screens/scan_result_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'app_routes.dart';

/// Builds the application's [GoRouter] with stateful bottom-tab navigation.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter createRouter() {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.home,
      routes: [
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
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final extra = state.extra;
            return ScanResultScreen(
              scanId: id,
              initialResult: extra is JobScanResult ? extra : null,
            );
          },
        ),
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    );
  }
}
