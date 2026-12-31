import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/risk_gauge.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../domain/entities/job_scan_result.dart';
import '../../domain/usecases/risk_assessment_advisor.dart';
import '../providers/scan_controller.dart';
import '../widgets/assessment_widgets.dart';
import '../widgets/red_flag_tile.dart';

/// Responsive interactive assessment report displaying warning risk level,
/// clear explanation, score factor breakdown, highlighted message phrases,
/// checkable safety recommendations, and detailed red flag cards.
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
        appBar: AppBar(title: const Text('Risk Assessment')),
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
    final report = RiskAssessmentAdvisor.build(result);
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
        RiskWarningBannerCard(report: report),
        if (report.doNotShareItems.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          DoNotShareWarningCard(
            items: report.doNotShareItems,
            level: result.riskLevel,
          ),
        ],
        if (report.categoryBreakdown.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          RiskCategoryBreakdownCard(
            breakdown: report.categoryBreakdown,
            riskLevel: result.riskLevel,
          ),
        ],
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

    final detailsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InteractiveRecommendationChecklist(
          recommendations: report.recommendations,
        ),
        const SizedBox(height: AppSpacing.lg),
        HighlightedOfferMessageCard(
          description: result.description,
          redFlags: result.redFlags,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppSectionHeader(
          title: 'Detected Red Flags (${result.redFlags.length})',
          subtitle: result.redFlags.isEmpty
              ? 'Clean scan result'
              : 'Each signal shows its risk impact and safety tip',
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
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => context.go(AppRoutes.scan),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              icon: const Icon(Icons.document_scanner_rounded, size: 18),
              label: const Text('Scan Another Offer'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.guide),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: const Text('Safety Guide'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.legalAwareness),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              icon: const Icon(Icons.balance_rounded, size: 18),
              label: const Text('Legal Help & Report'),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Assessment'),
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
                      Expanded(flex: 5, child: detailsColumn),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      summaryColumn,
                      const SizedBox(height: AppSpacing.xxl),
                      detailsColumn,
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
