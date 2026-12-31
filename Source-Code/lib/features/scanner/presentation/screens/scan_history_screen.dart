import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../domain/entities/job_scan_result.dart';
import '../providers/scan_controller.dart';
import '../widgets/scan_history_card.dart';

enum _HistoryFilter { all, flagged, safe }

/// Searchable and filterable list of all locally persisted job scans.
class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  final _searchController = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<JobScanResult> _applyFilters(List<JobScanResult> items) {
    final normalized = _query.trim().toLowerCase();
    return items.where((item) {
      final matchesFilter = switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.flagged => item.isFlagged,
        _HistoryFilter.safe => !item.isFlagged,
      };
      if (!matchesFilter) return false;
      if (normalized.isEmpty) return true;
      return item.jobTitle.toLowerCase().contains(normalized) ||
          item.companyName.toLowerCase().contains(normalized);
    }).toList();
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all scan history?'),
        content: const Text(
          'This removes every saved scan report stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ScanController>().clearAllScans();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ScanController>();
    final filtered = _applyFilters(controller.history);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          if (controller.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear all history',
              onPressed: () => _confirmClearAll(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: controller.history.isEmpty
            ? AppEmptyState(
                icon: Icons.history_rounded,
                title: 'No scan history yet',
                message:
                    'Scanned job offers are saved offline here for quick review.',
                actionLabel: 'Scan a job offer',
                onAction: () => context.go(AppRoutes.scan),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _query = value),
                          decoration: InputDecoration(
                            hintText: 'Search by job title or company',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            _FilterChipItem(
                              label: 'All (${controller.totalScans})',
                              selected: _filter == _HistoryFilter.all,
                              onSelected: () =>
                                  setState(() => _filter = _HistoryFilter.all),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _FilterChipItem(
                              label: 'Flagged (${controller.flaggedCount})',
                              selected: _filter == _HistoryFilter.flagged,
                              onSelected: () => setState(
                                () => _filter = _HistoryFilter.flagged,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _FilterChipItem(
                              label: 'Safe (${controller.safeCount})',
                              selected: _filter == _HistoryFilter.safe,
                              onSelected: () => setState(
                                () => _filter = _HistoryFilter.safe,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const AppEmptyState(
                            icon: Icons.filter_list_off_rounded,
                            title: 'No matching scans',
                            message:
                                'Try adjusting your search text or selected filter.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return ScanHistoryCard(
                                result: item,
                                onTap: () => context.push(
                                  AppRoutes.scanResultPath(item.id),
                                  extra: item,
                                ),
                                onDelete: () =>
                                    controller.deleteScan(item.id),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
    );
  }
}
