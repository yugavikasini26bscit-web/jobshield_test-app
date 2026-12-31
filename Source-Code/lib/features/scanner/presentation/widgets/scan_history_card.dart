import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/job_scan_result.dart';

/// Summary list card for a previously scanned job offer.
class ScanHistoryCard extends StatelessWidget {
  const ScanHistoryCard({
    super.key,
    required this.result,
    required this.onTap,
    this.onDelete,
  });

  final JobScanResult result;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final scoreColor = RiskScoreHelper.color(result.riskLevel);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: RiskScoreHelper.containerColor(
                result.riskLevel,
                Theme.of(context).brightness,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                '${result.riskScore}',
                style: textTheme.titleMedium?.copyWith(
                  color: scoreColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.jobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.companyName} · ${DateFormatter.formatRelative(result.scannedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    AppRiskBadge(level: result.riskLevel, compact: true),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${result.redFlags.length} flag${result.redFlags.length == 1 ? '' : 's'}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete scan',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            )
          else
            Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
