import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Interactive job offer assessment', () {
    testWidgets(
      'live preview updates across scam, caution, and safe samples and strict toggle',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final locator = await ServiceLocator.bootstrap();

        await tester.pumpWidget(
          JobShieldApp(
            serviceLocator: locator,
            initialLocation: AppRoutes.scan,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Live Risk Preview'), findsOneWidget);
        expect(find.text('0 / 20'), findsOneWidget);

        // Tap scam sample
        await tester.tap(find.text('Try scam sample'));
        await tester.pumpAndSettle();
        expect(
          find.text('High Scam Risk — Pause & Do Not Send Money or Data'),
          findsOneWidget,
        );

        // Tap caution sample
        await tester.tap(find.text('Try caution sample'));
        await tester.pumpAndSettle();
        expect(
          find.text('Caution — Verify Recruiter Before Responding'),
          findsOneWidget,
        );

        // Tap safe sample
        await tester.tap(find.text('Try safe sample'));
        await tester.pumpAndSettle();
        expect(
          find.text('Low Risk — Standard Verification Recommended'),
          findsOneWidget,
        );

        // Toggle back to scam sample and generate full risk report
        await tester.tap(find.text('Try scam sample'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Generate Full Risk Report'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Generate Full Risk Report'));
        await tester.pumpAndSettle();

        // Result screen warning banner, explanation, breakdown, inspector, checklist
        expect(find.text('Risk Assessment'), findsOneWidget);
        expect(find.text('TIER 60–100'), findsOneWidget);
        expect(find.text('Do Not Share Until Verified'), findsOneWidget);
        expect(find.text('Risk Factor Breakdown'), findsOneWidget);
        expect(find.text('Offer Text Inspector'), findsOneWidget);
        expect(find.text('Safety Recommendations'), findsOneWidget);
        expect(find.text('Refuse all fees and check deposits'), findsOneWidget);

        // Interact with recommendation checklist
        await tester.tap(find.text('Refuse all fees and check deposits'));
        await tester.pumpAndSettle();
        expect(find.textContaining('1 / '), findsOneWidget);
      },
    );
  });
}
