/// Severity level for an individual detected scam indicator.
enum RedFlagSeverity { low, medium, high }

/// Represents a single red flag found during job offer analysis.
class RedFlag {
  const RedFlag({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.weight,
    this.matchedPhrase,
  });

  final String id;
  final String title;
  final String description;
  final RedFlagSeverity severity;
  final int weight;
  final String? matchedPhrase;
}
