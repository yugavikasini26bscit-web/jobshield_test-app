import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/constants/storage_keys.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:jobshield/features/scanner/domain/repositories/scan_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Dashboard screen', () {
    testWidgets(
      'displays welcome message, quick actions, interactive learning progress, statistics, and recent activity',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({
          StorageKeys.onboardingComplete: true,
          StorageKeys.onboardingSkipped: false,
          StorageKeys.onboardingGoals: ['Internships', 'Remote Work'],
        });
        final locator = await ServiceLocator.bootstrap();

        // Seed two realistic scans (one safe, one high risk)
        await locator.scanController.scanOffer(
          const ScanRequest(
            jobTitle: 'Junior Flutter Developer',
            companyName: 'Acme Software Labs',
            recruiterEmail: 'careers@acmesoftware.com',
            sourceUrl: 'https://careers.acmesoftware.com/flutter',
            description:
                'Collaborate with mobile engineers to build cross-platform apps, write unit tests, and ship quarterly releases.',
          ),
        );
        await locator.scanController.scanOffer(
          const ScanRequest(
            jobTitle: 'Urgent Data Entry',
            companyName: 'FastHire',
            recruiterEmail: 'hr@gmail.com',
            sourceUrl: 'http://bit.ly/fake-job',
            description:
                'Urgent hiring! Contact on Telegram and pay a registration fee today to secure the role.',
          ),
        );

        await tester.pumpWidget(
          JobShieldApp(
            serviceLocator: locator,
            initialLocation: AppRoutes.home,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        // Welcome hero & goals
        expect(find.textContaining('Job Seeker'), findsOneWidget);
        expect(
          find.textContaining('Internships & Remote Work'),
          findsOneWidget,
        );

        // Quick actions
        expect(find.text('Quick Actions'), findsOneWidget);
        expect(find.text('Scan Offer'), findsWidgets);
        expect(find.text('Scan History'), findsOneWidget);
        expect(find.text('Safety Guide'), findsWidgets);
        expect(find.text('Preferences'), findsOneWidget);

        // Learning progress starts at 0% and updates interactively
        expect(find.text('Learning Progress'), findsOneWidget);
        expect(find.text('0 of 4 safety modules completed'), findsOneWidget);

        await tester.tap(find.text('Verification'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 4 safety modules completed'), findsOneWidget);
        expect(find.text('25%'), findsOneWidget);
        expect(
          locator.settingsController.isSafetyTipCompleted('verify_employer'),
          isTrue,
        );

        // Statistics & Risk Distribution
        expect(find.text('Statistics & Insights'), findsOneWidget);
        expect(find.text('Total Scans'), findsOneWidget);
        expect(find.text('Verified Safe'), findsOneWidget);
        expect(find.text('Flagged Offers'), findsOneWidget);
        expect(find.text('Avg. Risk Score'), findsOneWidget);
        expect(find.text('Risk Distribution'), findsOneWidget);
        expect(find.text('Safe: 1 (50%)'), findsOneWidget);
        expect(find.text('High Risk: 1 (50%)'), findsOneWidget);

        // Recent Activities includes scans, learned module, and onboarding
        expect(find.text('Recent Activities'), findsOneWidget);
        expect(find.text('Scanned Urgent Data Entry'), findsOneWidget);
        expect(find.text('Scanned Junior Flutter Developer'), findsOneWidget);
        expect(find.text('Completed Verification module'), findsOneWidget);
        expect(find.text('Completed interactive onboarding'), findsOneWidget);
      },
    );

    testWidgets(
      'shows clean mobile layout and syncs learning progress with Safety Guide',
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
            initialLocation: AppRoutes.home,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No activity yet'), findsOneWidget);
        expect(find.text('Run First Scan'), findsOneWidget);

        // Toggle Payments module directly on dashboard
        await tester.ensureVisible(find.text('Payments'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Payments'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 4 safety modules completed'), findsOneWidget);

        // Navigate to Safety Guide tab and confirm sync
        await tester.tap(find.text('Guide'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 4 modules marked learned'), findsOneWidget);
      },
    );
  });
}
