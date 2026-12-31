import 'package:material_ui/material_ui.dart';

import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../theme/app_typography.dart';
import '../utils/risk_score_helper.dart';

/// Theme-aware semantic pill badge displaying a scan's [RiskLevel].
class AppRiskBadge extends StatelessWidget {
  const AppRiskBadge({
    super.key,
    required this.level,
    this.compact = false,
  });

  final RiskLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg = RiskScoreHelper.colorOf(context, level);
    final bg = RiskScoreHelper.containerColorOf(context, level);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm + 2 : AppSpacing.md,
        vertical: compact ? 3.5 : 5.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: fg.withValues(alpha: 0.22), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            RiskScoreHelper.icon(level),
            size: compact ? 13 : 15,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            RiskScoreHelper.label(level),
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}
