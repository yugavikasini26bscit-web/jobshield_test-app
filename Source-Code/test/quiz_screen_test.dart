import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('QuizScreen', () {
    testWidgets(
      'completes Easy quiz with instant feedback, correct answer reveal, explanation, and final score',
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
            initialLocation: AppRoutes.quiz,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Choose Difficulty'), findsOneWidget);
        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);

        // Start Easy quiz
        await tester.tap(find.text('Easy'));
        await tester.pumpAndSettle();
        expect(find.text('Question 1 / 5'), findsOneWidget);

        // Q1: Correct answer
        await tester.tap(find.text('Decline and stop replying immediately'));
        await tester.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
        expect(
          find.textContaining('Correct Answer: Decline and stop replying'),
          findsOneWidget,
        );
        await tester.ensureVisible(find.text('Next Question'));
        await tester.tap(find.text('Next Question'));
        await tester.pumpAndSettle();

        // Q2: Intentionally wrong answer to verify feedback & correct answer reveal
        await tester.tap(find.text('acmelabs.hr2026@gmail.com'));
        await tester.pumpAndSettle();
        expect(
          find.text('Incorrect — review the right answer'),
          findsOneWidget,
        );
        expect(
          find.text('Correct Answer: careers@acmesoftware.com'),
          findsNothing,
        );
        expect(
          find.text('Correct Answer: careers@acmelabs.com'),
          findsOneWidget,
        );
        await tester.ensureVisible(find.text('Next Question'));
        await tester.tap(find.text('Next Question'));
        await tester.pumpAndSettle();

        // Q3: Correct
        await tester.tap(
          find.text('Only after signing a verified formal offer'),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Next Question'));
        await tester.tap(find.text('Next Question'));
        await tester.pumpAndSettle();

        // Q4: Correct
        await tester.tap(find.text('1930'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Next Question'));
        await tester.tap(find.text('Next Question'));
        await tester.pumpAndSettle();

        // Q5: Correct -> View Final Score
        await tester.tap(
          find.text('Earn \$500/day working 1 hour with no experience required!'),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('View Final Score'));
        await tester.tap(find.text('View Final Score'));
        await tester.pumpAndSettle();

        expect(find.text('80%'), findsOneWidget);
        expect(find.text('4 / 5'), findsOneWidget);
        expect(find.text('Scam-Proof Pro!'), findsOneWidget);
        expect(find.text('NEW BEST SCORE'), findsOneWidget);
        expect(find.text('Answer Review'), findsOneWidget);
        expect(locator.settingsController.bestQuizScoreFor('easy'), 4);
      },
    );

    testWidgets('renders quiz cleanly on mobile without overflow', (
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
          initialLocation: AppRoutes.quiz,
          enforceAuthGuard: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hard'));
      await tester.pumpAndSettle();
      expect(find.text('HARD'), findsOneWidget);
      expect(find.text('Question 1 / 5'), findsOneWidget);
    });
  });
}
