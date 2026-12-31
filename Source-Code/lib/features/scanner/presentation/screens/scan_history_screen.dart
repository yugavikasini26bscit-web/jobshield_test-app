import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../domain/entities/job_scan_result.dart';
import '../providers/scan_controller.dart';
import '../widgets/scan_history_card.dart';

enum _HistoryFilter { all, flagged, safe }

/// Responsive searchable and filterable scan history list/grid.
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
    final isWide = AppBreakpoints.isWide(context);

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
            : SingleChildScrollView(
                child: AppResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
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
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          ChoiceChip(
                            label: Text('All (${controller.totalScans})'),
                            selected: _filter == _HistoryFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _HistoryFilter.all),
                            showCheckmark: false,
                          ),
                          ChoiceChip(
                            label: Text('Flagged (${controller.flaggedCount})'),
                            selected: _filter == _HistoryFilter.flagged,
                            onSelected: (_) => setState(
                              () => _filter = _HistoryFilter.flagged,
                            ),
                            showCheckmark: false,
                          ),
                          ChoiceChip(
                            label: Text('Safe (${controller.safeCount})'),
                            selected: _filter == _HistoryFilter.safe,
                            onSelected: (_) =>
                                setState(() => _filter = _HistoryFilter.safe),
                            showCheckmark: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (filtered.isEmpty)
                        const AppEmptyState(
                          icon: Icons.filter_list_off_rounded,
                          title: 'No matching scans',
                          message:
                              'Try adjusting your search text or selected filter.',
                        )
                      else if (isWide)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = AppSpacing.md;
                            final cardWidth =
                                (constraints.maxWidth - spacing) / 2;
                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: [
                                for (final item in filtered)
                                  SizedBox(
                                    width: cardWidth,
                                    child: ScanHistoryCard(
                                      result: item,
                                      onTap: () => context.push(
                                        AppRoutes.scanResultPath(item.id),
                                        extra: item,
                                      ),
                                      onDelete: () =>
                                          controller.deleteScan(item.id),
                                    ),
                                  ),
                              ],
                            );
                          },
                        )
                      else
                        for (var i = 0; i < filtered.length; i++) ...[
                          ScanHistoryCard(
                            result: filtered[i],
                            onTap: () => context.push(
                              AppRoutes.scanResultPath(filtered[i].id),
                              extra: filtered[i],
                            ),
                            onDelete: () =>
                                controller.deleteScan(filtered[i].id),
                          ),
                          if (i != filtered.length - 1)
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
