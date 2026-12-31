import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/safety_guide/data/repositories/quiz_repository.dart';
import 'package:jobshield/features/safety_guide/domain/entities/quiz_question.dart';

void main() {
  const repository = QuizRepository();

  group('QuizRepository', () {
    test('provides 5 well-formed questions for every difficulty level', () {
      expect(repository.getAllQuestions().length, 15);
      for (final difficulty in QuizDifficulty.values) {
        final items = repository.getByDifficulty(difficulty);
        expect(items.length, 5, reason: 'Expected 5 questions for $difficulty');
        for (final q in items) {
          expect(q.options.length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(q.correctAnswer, isNotEmpty);
          expect(q.explanation, isNotEmpty);
        }
      }
    });
  });
}
