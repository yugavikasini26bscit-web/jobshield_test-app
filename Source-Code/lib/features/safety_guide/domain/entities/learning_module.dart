/// Represents one focused, bite-sized lesson inside a learning module.
class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.order,
    required this.title,
    required this.durationMinutes,
    required this.summary,
    required this.redFlagExample,
    required this.safePractice,
  });

  final String id;
  final int order;
  final String title;
  final int durationMinutes;
  final String summary;
  final String redFlagExample;
  final String safePractice;
}

/// Categorized learning module containing multiple lessons and metadata.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.lessons,
  });

  final String id;
  final String category;
  final String title;
  final String description;
  final String difficulty;
  final List<LearningLesson> lessons;

  int get totalMinutes =>
      lessons.fold<int>(0, (sum, lesson) => sum + lesson.durationMinutes);

  List<String> get lessonIds => lessons.map((l) => l.id).toList();
}
