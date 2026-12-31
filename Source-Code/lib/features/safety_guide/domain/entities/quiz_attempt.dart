/// Immutable record of one completed scam-awareness quiz attempt.
class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.difficultyName,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final String id;
  final String difficultyName;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  double get ratio => totalQuestions <= 0 ? 0.0 : score / totalQuestions;
  int get percent => (ratio * 100).round();
  bool get isHighScore => percent >= 80;

  Map<String, dynamic> toJson() => {
    'id': id,
    'difficultyName': difficultyName,
    'score': score,
    'totalQuestions': totalQuestions,
    'completedAt': completedAt.toIso8601String(),
  };

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String? ?? '',
      difficultyName: json['difficultyName'] as String? ?? 'easy',
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 5,
      completedAt:
          DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
