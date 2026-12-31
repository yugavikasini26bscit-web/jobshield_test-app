import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GlobalSearchScreen', () {
    testWidgets(
      'searches lessons, legal topics, and scam indicators with category filters',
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
            initialLocation: AppRoutes.search,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Search JobShield'), findsOneWidget);
        expect(find.text('Popular Searches'), findsOneWidget);

        // Tap popular suggestion chip "Telegram"
        await tester.tap(find.text('Telegram'));
        await tester.pumpAndSettle();
        expect(
          find.text('Off-platform Telegram or WhatsApp interview'),
          findsOneWidget,
        );
        expect(
          find.text('Spot Telegram & WhatsApp-only hiring'),
          findsOneWidget,
        );

        // Filter to Scam Indicators only
        await tester.tap(find.textContaining('Scam Indicators ('));
        await tester.pumpAndSettle();
        expect(
          find.text('Off-platform Telegram or WhatsApp interview'),
          findsOneWidget,
        );
        expect(
          find.text('Spot Telegram & WhatsApp-only hiring'),
          findsNothing,
        );

        // Search for Indian law section
        await tester.enterText(find.byType(TextField), '318');
        await tester.tap(find.textContaining('All ('));
        await tester.pumpAndSettle();
        expect(
          find.text('Section 318 — Cheating & Dishonest Inducement'),
          findsOneWidget,
        );

        // Verify empty state
        await tester.enterText(find.byType(TextField), 'nonexistenttermxyz');
        await tester.pumpAndSettle();
        expect(find.text('No matching results'), findsOneWidget);
      },
    );

    testWidgets('renders global search cleanly on mobile without overflow', (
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
          initialLocation: AppRoutes.search,
          enforceAuthGuard: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('1930'));
      await tester.pumpAndSettle();
      expect(find.text('National Cyber Crime Helpline'), findsOneWidget);
    });
  });
}
