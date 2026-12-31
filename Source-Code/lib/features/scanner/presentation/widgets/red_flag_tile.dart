import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/red_flag.dart';

/// Displays an individual detected scam red flag with theme-aware severity styling.
class RedFlagTile extends StatelessWidget {
  const RedFlagTile({super.key, required this.flag});

  final RedFlag flag;

  Color _accentColor(BuildContext context) => switch (flag.severity) {
    RedFlagSeverity.low => Theme.of(context).colorScheme.primary,
    RedFlagSeverity.medium => context.tokens.cautionColor,
    RedFlagSeverity.high => context.tokens.highRiskColor,
  };

  Color _containerColor(BuildContext context) => switch (flag.severity) {
    RedFlagSeverity.low => Theme.of(context).colorScheme.primaryContainer,
    RedFlagSeverity.medium => context.tokens.cautionContainer,
    RedFlagSeverity.high => context.tokens.highRiskContainer,
  };

  IconData _icon() => switch (flag.severity) {
    RedFlagSeverity.low => Icons.info_outline_rounded,
    RedFlagSeverity.medium => Icons.warning_amber_rounded,
    RedFlagSeverity.high => Icons.gpp_maybe_rounded,
  };

  String _severityLabel() => switch (flag.severity) {
    RedFlagSeverity.low => 'LOW',
    RedFlagSeverity.medium => 'MEDIUM',
    RedFlagSeverity.high => 'HIGH',
  };

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor(context);
    final bg = _containerColor(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon(), size: 20, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        flag.title,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        _severityLabel(),
                        style: TextStyle(
                          color: accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  flag.description,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                if (flag.matchedPhrase != null) ...[
                  const SizedBox(height: AppSpacing.sm + 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.tokens.surfaceElevated,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Signal: "${flag.matchedPhrase}"',
                      style: textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
