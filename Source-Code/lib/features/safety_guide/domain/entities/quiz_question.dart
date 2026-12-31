/// Difficulty tiers for the interactive JobShield scam-awareness quiz.
enum QuizDifficulty {
  easy('Easy', 'Fundamentals', 'Core rules for spotting obvious job scams.'),
  medium(
    'Medium',
    'Real Scenarios',
    'Realistic recruiter emails, links, and interview traps.',
  ),
  hard(
    'Hard',
    'Expert & Legal',
    'Subtle impersonation tactics, check scams, and Indian law.',
  );

  const QuizDifficulty(this.label, this.subtitle, this.description);

  final String label;
  final String subtitle;
  final String description;
}

/// Immutable multiple-choice question with explanation shown after answering.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.difficulty,
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  }) : assert(correctIndex >= 0);

  final String id;
  final QuizDifficulty difficulty;
  final String category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctAnswer => options[correctIndex];
}
