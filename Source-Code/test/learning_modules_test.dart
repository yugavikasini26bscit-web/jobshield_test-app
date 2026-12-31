import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/safety_guide/data/repositories/learning_modules_repository.dart';
import 'package:jobshield/features/safety_guide/presentation/providers/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = LearningModulesRepository();

  group('LearningModulesRepository & lesson progress', () {
    test('provides 4 categorized modules with 12 organized lessons', () {
      final modules = repository.getModules();
      expect(modules.length, 4);
      expect(repository.totalLessons, 12);
      expect(
        modules.map((m) => m.category),
        containsAll(['Verification', 'Payments', 'Privacy', 'Process']),
      );
      for (final module in modules) {
        expect(module.lessons.length, 3);
        expect(module.totalMinutes, greaterThan(0));
      }
    });

    test('persists lesson progress and syncs parent module completion', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = SettingsController(prefs);
      await controller.load();

      final module = repository.findById('verify_employer')!;
      final lessonIds = module.lessonIds;

      expect(controller.lessonProgressFor(lessonIds), 0.0);
      expect(controller.isSafetyTipCompleted(module.id), isFalse);

      await controller.toggleLessonCompleted(
        lessonIds[0],
        moduleId: module.id,
        moduleLessonIds: lessonIds,
      );
      await controller.toggleLessonCompleted(
        lessonIds[1],
        moduleId: module.id,
        moduleLessonIds: lessonIds,
      );
      expect(controller.completedLessonsIn(lessonIds), 2);
      expect(controller.isSafetyTipCompleted(module.id), isFalse);

      // Completing the final lesson automatically marks the parent module done
      await controller.toggleLessonCompleted(
        lessonIds[2],
        moduleId: module.id,
        moduleLessonIds: lessonIds,
      );
      expect(controller.lessonProgressFor(lessonIds), 1.0);
      expect(controller.isSafetyTipCompleted(module.id), isTrue);

      // Reload verifies SharedPreferences persistence
      final reloaded = SettingsController(prefs);
      await reloaded.load();
      expect(reloaded.completedLessonCount, 3);
      expect(reloaded.isSafetyTipCompleted(module.id), isTrue);
    });
  });
}
