import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('JobShield renders navigation shell and switches tabs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final locator = await ServiceLocator.bootstrap();

    await tester.pumpWidget(JobShieldApp(serviceLocator: locator));
    await tester.pumpAndSettle();

    expect(find.text('JobShield'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan Job Offer'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Safety Guide'), findsOneWidget);
  });
}
