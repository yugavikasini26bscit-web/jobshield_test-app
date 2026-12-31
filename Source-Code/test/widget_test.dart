import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/constants/app_constants.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Splash auto-navigates to onboarding and then login when signed out',
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final locator = await ServiceLocator.bootstrap();

      await tester.pumpWidget(
        JobShieldApp(
          serviceLocator: locator,
          splashDelay: const Duration(milliseconds: 800),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.appTagline), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('JOBSHIELD OBJECTIVE'), findsOneWidget);
      expect(find.text('1 / 5'), findsOneWidget);

      await tester.tap(find.text('Remote Work'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('SMART DETECTION'), findsOneWidget);
      expect(find.text('2 / 5'), findsOneWidget);

      await tester.tap(find.text('Safe Offer'));
      await tester.pumpAndSettle();
      expect(find.text('Looks Safe (0) · Verified Domain'), findsOneWidget);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 5'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(locator.settingsController.hasCompletedOnboarding, isTrue);
      expect(locator.settingsController.hasSkippedOnboarding, isTrue);
      expect(
        locator.settingsController.onboardingGoals,
        containsAll(['Internships', 'Remote Work']),
      );
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    },
  );

  testWidgets('JobShield renders mobile bottom bar and switches tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.bootstrap();

    await tester.pumpWidget(
      JobShieldApp(
        serviceLocator: locator,
        initialLocation: AppRoutes.home,
        enforceAuthGuard: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('JobShield'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan Job Offer'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Safety Guide'), findsOneWidget);
  });

  testWidgets(
    'JobShield adapts to NavigationRail on wide screens and toggles theme',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final locator = await ServiceLocator.bootstrap();

      await tester.pumpWidget(
        JobShieldApp(
          serviceLocator: locator,
          initialLocation: AppRoutes.home,
          enforceAuthGuard: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Security Overview'), findsOneWidget);

      await tester.tap(find.byTooltip('Switch to dark theme'));
      await tester.pumpAndSettle();
      expect(locator.settingsController.themeMode, ThemeMode.dark);
    },
  );
}
