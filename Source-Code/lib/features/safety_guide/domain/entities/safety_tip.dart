/// Immutable domain entity representing a job-safety best practice tip.
class SafetyTip {
  const SafetyTip({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.checklist,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final List<String> checklist;
}
