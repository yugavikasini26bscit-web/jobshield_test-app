import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/safety_guide/data/repositories/safety_guide_repository.dart';
import 'features/safety_guide/presentation/providers/settings_controller.dart';
import 'features/scanner/presentation/providers/scan_controller.dart';

/// Root widget configuring dependency providers, theming, and GoRouter navigation.
class JobShieldApp extends StatefulWidget {
  const JobShieldApp({
    super.key,
    required this.serviceLocator,
    this.initialLocation = AppRoutes.splash,
    this.splashDelay = const Duration(milliseconds: 2400),
  });

  final ServiceLocator serviceLocator;
  final String initialLocation;
  final Duration splashDelay;

  @override
  State<JobShieldApp> createState() => _JobShieldAppState();
}

class _JobShieldAppState extends State<JobShieldApp> {
  late final GoRouter _router = AppRouter.createRouter(
    initialLocation: widget.initialLocation,
    splashDelay: widget.splashDelay,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locator = widget.serviceLocator;

    return MultiProvider(
      providers: [
        Provider<SafetyGuideRepository>.value(
          value: locator.safetyGuideRepository,
        ),
        ChangeNotifierProvider<ScanController>.value(
          value: locator.scanController,
        ),
        ChangeNotifierProvider<SettingsController>.value(
          value: locator.settingsController,
        ),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
