import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/risk_gauge.dart';
import '../../domain/entities/job_scan_result.dart';
import '../providers/scan_controller.dart';
import '../widgets/red_flag_tile.dart';

/// Responsive detailed report showing the risk gauge, verdict, and red flag breakdown.
class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({
    super.key,
    required this.scanId,
    this.initialResult,
  });

  final String scanId;
  final JobScanResult? initialResult;

  Future<void> _confirmDelete(
    BuildContext context,
    JobScanResult result,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this scan?'),
        content: Text('Remove "${result.jobTitle}" from your local history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;
    await context.read<ScanController>().deleteScan(result.id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ScanController>();
    final result = initialResult ?? controller.findById(scanId);

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scan Report')),
        body: AppEmptyState(
          icon: Icons.search_off_rounded,
          title: 'Scan not found',
          message: 'This scan report may have been deleted from your history.',
          actionLabel: 'Back',
          onAction: () => context.pop(),
        ),
      );
    }

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final riskColor = RiskScoreHelper.colorOf(context, result.riskLevel);
    final riskContainer = RiskScoreHelper.containerColorOf(
      context,
      result.riskLevel,
    );
    final useTwoColumns =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.twoColumnForm;

    final summaryColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              RiskGauge(score: result.riskScore, level: result.riskLevel),
              const SizedBox(height: AppSpacing.md),
              AppRiskBadge(level: result.riskLevel),
              const SizedBox(height: AppSpacing.md + 2),
              Text(
                result.jobTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${result.companyName} · ${DateFormatter.formatDateTime(result.scannedAt)}',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          color: riskContainer,
          borderColor: riskColor.withValues(alpha: 0.35),
          showShadow: false,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                RiskScoreHelper.icon(result.riskLevel),
                color: riskColor,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  RiskScoreHelper.recommendation(result.riskLevel),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (result.recruiterEmail != null || result.sourceUrl != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Submitted Metadata', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.md),
                if (result.recruiterEmail != null)
                  _MetaRow(
                    icon: Icons.alternate_email_rounded,
                    label: 'Recruiter Email',
                    value: result.recruiterEmail!,
                  ),
                if (result.recruiterEmail != null && result.sourceUrl != null)
                  const Divider(height: AppSpacing.xl),
                if (result.sourceUrl != null)
                  _MetaRow(
                    icon: Icons.link_rounded,
                    label: 'Source URL',
                    value: result.sourceUrl!,
                  ),
              ],
            ),
          ),
        ],
      ],
    );

    final flagsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: 'Detected Red Flags (${result.redFlags.length})',
          subtitle: result.redFlags.isEmpty
              ? 'Clean scan result'
              : 'Signals contributing to the risk score',
        ),
        const SizedBox(height: AppSpacing.md),
        if (result.redFlags.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: riskColor),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Text(
                    'No heuristic red flags were triggered by this job offer.',
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < result.redFlags.length; i++) ...[
            RedFlagTile(flag: result.redFlags[i]),
            if (i != result.redFlags.length - 1)
              const SizedBox(height: AppSpacing.md),
          ],
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Report'),
        actions: [
          IconButton(
            tooltip: 'Delete scan',
            onPressed: () => _confirmDelete(context, result),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            child: useTwoColumns
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: summaryColumn),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(flex: 5, child: flagsColumn),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      summaryColumn,
                      const SizedBox(height: AppSpacing.xxl),
                      flagsColumn,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 19, color: colors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.labelSmall),
              const SizedBox(height: 1),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
