import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LegalAwarenessScreen', () {
    testWidgets(
      'displays Indian laws, official portals, reporting checklist, and disclaimer',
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
            initialLocation: AppRoutes.legalAwareness,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Legal Awareness & Reporting'), findsOneWidget);
        expect(find.text('Relevant Indian Laws'), findsOneWidget);
        expect(find.text('Section 318'), findsOneWidget);
        expect(find.text('Section 66D'), findsOneWidget);
        expect(find.text('Official References & Portals'), findsOneWidget);
        expect(find.text('1930'), findsOneWidget);
        expect(find.text('https://cybercrime.gov.in'), findsOneWidget);
        expect(find.text('Educational Disclaimer'), findsOneWidget);

        // Toggle reporting checklist step
        expect(find.text('0 of 6 steps checked off'), findsOneWidget);
        await tester.tap(find.text('1. Stop replying and pause payments'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 6 steps checked off'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from Safety Guide to Legal Awareness on mobile without overflow',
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
            initialLocation: AppRoutes.guide,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Legal Awareness & Reporting (India)'));
        await tester.pumpAndSettle();
        expect(find.text('Legal Awareness & Reporting'), findsOneWidget);
        expect(find.text('How to Report Fraud'), findsOneWidget);
      },
    );
  });
}
