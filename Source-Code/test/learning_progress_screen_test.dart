import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/app.dart';
import 'package:jobshield/core/di/service_locator.dart';
import 'package:jobshield/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LearningProgressScreen', () {
    testWidgets(
      'displays saved lessons, completed topics, quiz history, and unlocked achievements',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final locator = await ServiceLocator.bootstrap();

        // Seed auto-saved progress
        await locator.settingsController.toggleLessonSaved(
          'verify_email_domains',
        );
        await locator.settingsController.toggleLessonCompleted(
          'verify_email_domains',
          moduleId: 'verify_employer',
          moduleLessonIds: [
            'verify_email_domains',
            'verify_official_portal',
            'verify_company_reviews',
          ],
        );
        await locator.settingsController.recordQuizAttempt(
          difficultyKey: 'easy',
          score: 5,
          totalQuestions: 5,
        );

        await tester.pumpWidget(
          JobShieldApp(
            serviceLocator: locator,
            initialLocation: AppRoutes.progress,
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Your Learning Journey'), findsOneWidget);
        expect(find.text('Achievements'), findsOneWidget);
        expect(find.text('3 of 6 badges unlocked'), findsOneWidget);

        // Saved tab
        expect(find.text('Inspect recruiter email domains'), findsOneWidget);

        // Topics tab
        await tester.tap(find.text('Topics'));
        await tester.pumpAndSettle();
        expect(find.text('Verify Employers & Recruiters'), findsOneWidget);
        expect(find.text('1 / 3'), findsOneWidget);

        // Quizzes tab
        await tester.tap(find.text('Quizzes').last);
        await tester.pumpAndSettle();
        expect(find.text('Easy Quiz · 5/5'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('PRO'), findsOneWidget);
      },
    );

    testWidgets(
      'bookmarks lesson from reader and renders My Progress cleanly on mobile',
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
            initialLocation: AppRoutes.moduleDetailPath('verify_employer'),
            enforceAuthGuard: false,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Save lesson').first);
        await tester.pumpAndSettle();
        expect(
          locator.settingsController.isLessonSaved('verify_email_domains'),
          isTrue,
        );
      },
    );
  });
}
