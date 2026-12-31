import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../data/repositories/global_search_repository.dart';
import '../../domain/entities/search_item.dart';

/// Fast offline global search across lessons, Indian legal topics, reporting
/// resources, and scam red-flag indicators with live category filters.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _queryController;
  SearchCategory _selectedCategory = SearchCategory.all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _queryController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    _queryController.text = value;
    _queryController.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);
  }

  void _clearAll() {
    _queryController.clear();
    setState(() {
      _query = '';
      _selectedCategory = SearchCategory.all;
    });
  }

  Color _accentFor(BuildContext context, SearchCategory category) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return switch (category) {
      SearchCategory.lesson => colors.secondary,
      SearchCategory.legal => colors.primary,
      SearchCategory.indicator => tokens.highRiskColor,
      SearchCategory.all => colors.primary,
    };
  }

  Color _containerFor(BuildContext context, SearchCategory category) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return switch (category) {
      SearchCategory.lesson => colors.secondaryContainer,
      SearchCategory.legal => colors.primaryContainer,
      SearchCategory.indicator => tokens.highRiskContainer,
      SearchCategory.all => colors.primaryContainer,
    };
  }

  IconData _iconFor(SearchCategory category) => switch (category) {
    SearchCategory.lesson => Icons.menu_book_rounded,
    SearchCategory.legal => Icons.balance_rounded,
    SearchCategory.indicator => Icons.warning_amber_rounded,
    SearchCategory.all => Icons.search_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final searchRepo = context.read<GlobalSearchRepository>();
    final counts = searchRepo.countByCategory(_query);
    final results = searchRepo.search(
      query: _query,
      category: _selectedCategory,
    );
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Search JobShield')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            maxWidth: 840,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _queryController,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText:
                        'Search lessons, Indian laws, 1930, scam indicators...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () => _applyQuery(''),
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Live category filter chips with counts
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final category in SearchCategory.values)
                      ChoiceChip(
                        avatar: category == SearchCategory.all
                            ? null
                            : Icon(
                                _iconFor(category),
                                size: 15,
                                color: _selectedCategory == category
                                    ? _accentFor(context, category)
                                    : colors.onSurfaceVariant,
                              ),
                        label: Text(
                          '${category.label} (${counts[category] ?? 0})',
                        ),
                        selected: _selectedCategory == category,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                  ],
                ),
                if (_query.trim().isEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Popular Searches', style: textTheme.labelMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final suggestion
                          in GlobalSearchRepository.suggestedQueries)
                        ActionChip(
                          avatar: const Icon(Icons.trending_up_rounded, size: 15),
                          label: Text(suggestion),
                          onPressed: () => _applyQuery(suggestion),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _query.trim().isEmpty
                            ? 'Browse All Results (${results.length})'
                            : 'Relevant Results (${results.length})',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    if (_query.trim().isNotEmpty ||
                        _selectedCategory != SearchCategory.all)
                      TextButton(
                        onPressed: _clearAll,
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (results.isEmpty)
                  AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching results',
                    message:
                        'Try searching for keywords like "fee", "Telegram", "BNS 318", or switch to the All category.',
                    actionLabel: 'Reset Search',
                    onAction: _clearAll,
                  )
                else
                  for (var i = 0; i < results.length; i++) ...[
                    _SearchResultCard(
                      entry: results[i],
                      accent: _accentFor(context, results[i].category),
                      background: _containerFor(context, results[i].category),
                      icon: _iconFor(results[i].category),
                      onTap: () => context.push(results[i].route),
                    ),
                    if (i != results.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.entry,
    required this.accent,
    required this.background,
    required this.icon,
    required this.onTap,
  });

  final SearchEntry entry;
  final Color accent;
  final Color background;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        entry.category.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: accent,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    Text(
                      entry.badge,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(entry.title, style: textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(
                  entry.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.chevron_right_rounded,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
