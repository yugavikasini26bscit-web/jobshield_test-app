import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/job_scan_result.dart';

/// Polished summary card for a previously scanned job offer.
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
    final scoreColor = RiskScoreHelper.colorOf(context, result.riskLevel);
    final scoreBg = RiskScoreHelper.containerColorOf(context, result.riskLevel);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 3),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: scoreBg,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: scoreColor.withValues(alpha: 0.24),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${result.riskScore}',
                  style: textTheme.titleMedium?.copyWith(
                    color: scoreColor,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
                Text(
                  'RISK',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: scoreColor.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.jobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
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
                const SizedBox(height: 7),
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppRiskBadge(level: result.riskLevel, compact: true),
                    Text(
                      '${result.redFlags.length} flag${result.redFlags.length == 1 ? '' : 's'}',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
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
