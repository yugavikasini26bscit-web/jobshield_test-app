import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ScamCheckerScreen', () {
    testWidgets(
      'switches across payment, recruiter, and offer checkers with warning indicators and explanations',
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
            initialLocation: AppRoutes.checker,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        // Tab 1: Suspicious Payments
        expect(find.text('Suspicious Payment Checker'), findsOneWidget);
        expect(find.text('Warning Indicator'), findsOneWidget);
        await tester.tap(find.text('Try suspicious sample'));
        await tester.pumpAndSettle();
        expect(find.text('Gift card payment requested'), findsOneWidget);
        expect(find.text('Advance fee phrasing detected'), findsOneWidget);
        expect(find.text('Urgent payment pressure'), findsOneWidget);

        // Switch to safe sample
        await tester.tap(find.text('Try safe sample'));
        await tester.pumpAndSettle();
        expect(find.text('Identified Red Flags (0)'), findsOneWidget);

        // Tab 2: Fake Recruiter
        await tester.tap(find.text('Recruiter'));
        await tester.pumpAndSettle();
        expect(find.text('Fake Recruiter Checker'), findsOneWidget);
        await tester.tap(find.text('Try suspicious sample'));
        await tester.pumpAndSettle();
        expect(find.text('Recruiter uses WhatsApp or Telegram'), findsOneWidget);
        expect(
          find.text('Email domain does not match company'),
          findsOneWidget,
        );

        // Tab 3: Unrealistic Offer
        await tester.tap(find.text('Offer'));
        await tester.pumpAndSettle();
        expect(find.text('Unrealistic Offer Checker'), findsOneWidget);
        await tester.tap(find.text('Try suspicious sample'));
        await tester.pumpAndSettle();
        expect(
          find.text('Instant job offer with no interview'),
          findsOneWidget,
        );
        expect(find.text('Guaranteed easy income promised'), findsOneWidget);
        expect(find.text('Unusually high compensation claim'), findsOneWidget);
      },
    );

    testWidgets(
      'opens recruiter tab cleanly on mobile via query parameter without overflow',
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
            initialLocation: AppRoutes.checkerPath('recruiter'),
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Fake Recruiter Checker'), findsOneWidget);
        await tester.tap(find.text('Try suspicious sample'));
        await tester.pumpAndSettle();
        expect(find.text('Recruiter uses WhatsApp or Telegram'), findsOneWidget);
      },
    );
  });
}
