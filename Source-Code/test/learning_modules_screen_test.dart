import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Learning modules & lesson reader UI', () {
    testWidgets(
      'filters modules, opens lesson reader, and updates completion progress',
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
            initialLocation: AppRoutes.learn,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Scam Defense Modules'), findsOneWidget);
        expect(
          find.text('0 of 12 lessons completed · 0 of 4 modules mastered'),
          findsOneWidget,
        );

        // Filter to Payments category
        await tester.tap(find.text('Payments'));
        await tester.pumpAndSettle();
        expect(find.text('Spot Advance-Fee & Check Scams'), findsOneWidget);
        expect(find.text('Verify Employers & Recruiters'), findsNothing);

        // Open module detail screen
        await tester.tap(find.text('Start Module'));
        await tester.pumpAndSettle();
        expect(find.text('0 of 3 lessons completed'), findsOneWidget);
        expect(find.text('Why real jobs never charge fees'), findsOneWidget);

        // Mark first lesson complete
        await tester.ensureVisible(find.text('Mark Lesson Complete').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark Lesson Complete').first);
        await tester.pumpAndSettle();
        expect(find.text('1 of 3 lessons completed'), findsOneWidget);
        expect(find.text('33%'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Learning Modules cleanly on mobile without overflow',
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
            initialLocation: AppRoutes.learn,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Learning Modules'), findsOneWidget);
        expect(find.text('Verify Employers & Recruiters'), findsOneWidget);
      },
    );
  });
}
