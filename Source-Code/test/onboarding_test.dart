import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/constants/storage_keys.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Onboarding persistence and flows', () {
    testWidgets(
      'walks through all 5 interactive slides and persists completion',
      (tester) async {
        tester.view.physicalSize = const Size(430, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final locator = await ServiceLocator.bootstrap();

        await tester.pumpWidget(
          JobShieldApp(
            serviceLocator: locator,
            initialLocation: AppRoutes.onboarding,
          ),
        );
        await tester.pumpAndSettle();

        // Slide 1: Objective & Goal Selection
        expect(find.text('JOBSHIELD OBJECTIVE'), findsOneWidget);
        expect(find.text('1 / 5'), findsOneWidget);
        await tester.tap(find.text('Freelance'));
        await tester.pumpAndSettle();
        expect(find.text('2 focuses selected'), findsOneWidget);

        // Slide 2: Interactive Scam vs Safe Demo
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('SMART DETECTION'), findsOneWidget);
        expect(find.text('2 / 5'), findsOneWidget);
        expect(find.text('High Risk (92) · Fee & Telegram'), findsOneWidget);
        await tester.tap(find.text('Safe Offer'));
        await tester.pumpAndSettle();
        expect(find.text('Looks Safe (0) · Verified Domain'), findsOneWidget);

        // Slide 3: Interactive Risk Score Explorer
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('CLEAR RISK SCORING'), findsOneWidget);
        expect(find.text('3 / 5'), findsOneWidget);
        await tester.tap(find.text('Caution (30–59)'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Verify the recruiter domain and never send payment or ID scans.',
          ),
          findsOneWidget,
        );

        // Slide 4: Interactive Core Features Toolkit
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('BUILT-IN TOOLKIT'), findsOneWidget);
        expect(find.text('4 / 5'), findsOneWidget);
        expect(find.text('Instant Message Scanner'), findsOneWidget);
        await tester.tap(find.text('History'));
        await tester.pumpAndSettle();
        expect(find.text('Searchable Scan History'), findsOneWidget);
        await tester.tap(find.text('Guide'));
        await tester.pumpAndSettle();
        expect(find.text('Actionable Safety Guide'), findsOneWidget);

        // Slide 5: Privacy & Strict Detection toggle
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE & OFFLINE FIRST'), findsOneWidget);
        expect(find.text('5 / 5'), findsOneWidget);
        expect(find.text('Strict Protection Active'), findsOneWidget);

        await tester.tap(find.text('Enable Strict Detection'));
        await tester.pumpAndSettle();
        expect(locator.settingsController.strictDetection, isFalse);
        expect(find.text('Standard Protection Active'), findsOneWidget);

        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        expect(locator.settingsController.hasCompletedOnboarding, isTrue);
        expect(locator.settingsController.hasSkippedOnboarding, isFalse);
        expect(
          locator.settingsController.onboardingGoals,
          containsAll(['Internships', 'Freelance']),
        );
        expect(find.text('Welcome back'), findsOneWidget);
      },
    );

    testWidgets(
      'skips onboarding automatically on launch once completed or skipped',
      (tester) async {
        tester.view.physicalSize = const Size(430, 920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({
          StorageKeys.onboardingComplete: true,
          StorageKeys.onboardingSkipped: true,
        });
        final locator = await ServiceLocator.bootstrap();

        await tester.pumpWidget(
          JobShieldApp(
            serviceLocator: locator,
            splashDelay: const Duration(milliseconds: 500),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();

        expect(find.text('JOBSHIELD OBJECTIVE'), findsNothing);
        expect(find.text('Welcome back'), findsOneWidget);
      },
    );

    testWidgets('skip action saves skipped state and shows replay hint', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final locator = await ServiceLocator.bootstrap();

      await tester.pumpWidget(
        JobShieldApp(
          serviceLocator: locator,
          initialLocation: AppRoutes.onboarding,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(locator.settingsController.hasCompletedOnboarding, isTrue);
      expect(locator.settingsController.hasSkippedOnboarding, isTrue);
      expect(
        find.text('Onboarding skipped. Replay anytime from Settings.'),
        findsOneWidget,
      );
      expect(find.text('Welcome back'), findsOneWidget);

      // Reset clears both flags so onboarding runs again.
      await locator.settingsController.resetOnboarding();
      expect(locator.settingsController.hasCompletedOnboarding, isFalse);
      expect(locator.settingsController.hasSkippedOnboarding, isFalse);
    });
  });
}
