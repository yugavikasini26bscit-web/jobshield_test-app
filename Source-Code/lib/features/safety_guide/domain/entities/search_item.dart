/// Categories supported by JobShield's offline global search.
enum SearchCategory {
  all('All'),
  lesson('Lessons'),
  legal('Legal'),
  indicator('Scam Indicators');

  const SearchCategory(this.label);
  final String label;
}

/// Unified searchable record representing a lesson, legal topic, or scam indicator.
class SearchEntry {
  const SearchEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.route,
    this.keywords = const [],
  });

  final String id;
  final SearchCategory category;
  final String title;
  final String subtitle;
  final String badge;
  final String route;
  final List<String> keywords;
}
