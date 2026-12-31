import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('JobShield renders mobile bottom bar and switches tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.bootstrap();

    await tester.pumpWidget(JobShieldApp(serviceLocator: locator));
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

  testWidgets('JobShield adapts to NavigationRail on wide screens and toggles theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.bootstrap();

    await tester.pumpWidget(JobShieldApp(serviceLocator: locator));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Security Overview'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    expect(locator.settingsController.themeMode, ThemeMode.dark);
  });
}
