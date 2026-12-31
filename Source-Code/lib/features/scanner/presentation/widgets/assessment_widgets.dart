import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/job_scan_result.dart';
import '../../domain/entities/red_flag.dart';
import '../../domain/usecases/risk_assessment_advisor.dart';

/// Real-time pre-scan risk estimator updating live as the user enters offer text.
class LiveRiskPreviewCard extends StatelessWidget {
  const LiveRiskPreviewCard({
    super.key,
    required this.previewResult,
    required this.charCount,
    required this.minChars,
  });

  final JobScanResult? previewResult;
  final int charCount;
  final int minChars;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    if (previewResult == null) {
      final readyProgress = (charCount / minChars).clamp(0.0, 1.0);
      return AppCard(
        color: tokens.surfaceElevated,
        showShadow: false,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.radar_rounded, size: 20, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Live Risk Preview',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '$charCount / $minChars',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: LinearProgressIndicator(
                value: readyProgress,
                minHeight: 5,
                backgroundColor: tokens.borderColor,
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Start pasting a job message or try a sample preset to preview warning risk levels instantly.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    final result = previewResult!;
    final color = RiskScoreHelper.colorOf(context, result.riskLevel);
    final bg = RiskScoreHelper.containerColorOf(context, result.riskLevel);
    final report = RiskAssessmentAdvisor.build(result);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: color.withValues(alpha: 0.40), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(RiskScoreHelper.icon(result.riskLevel), color: color, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Live Risk Preview',
                  style: textTheme.titleSmall?.copyWith(color: color),
                ),
              ),
              AppRiskBadge(level: result.riskLevel, compact: true),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${result.riskScore}',
                style: textTheme.headlineLarge?.copyWith(
                  color: color,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ 100 · ${result.redFlags.length} signal${result.redFlags.length == 1 ? '' : 's'}',
                  style: textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: (result.riskScore / 100).clamp(0.04, 1.0),
              minHeight: 7,
              backgroundColor: colors.surface.withValues(alpha: 0.55),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(
            report.warningHeadline,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent warning verdict card with risk range pill and clear explanation.
class RiskWarningBannerCard extends StatelessWidget {
  const RiskWarningBannerCard({
    super.key,
    required this.report,
  });

  final RiskAssessmentReport report;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final riskColor = RiskScoreHelper.colorOf(context, report.level);
    final riskBg = RiskScoreHelper.containerColorOf(context, report.level);

    return AppCard(
      color: riskBg,
      borderColor: riskColor.withValues(alpha: 0.42),
      showShadow: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  RiskScoreHelper.icon(report.level),
                  color: riskColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: riskColor,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            'TIER ${report.riskTierRange}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.warningHeadline,
                      style: textTheme.titleSmall?.copyWith(color: riskColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            report.explanation,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              height: 1.46,
            ),
          ),
        ],
      ),
    );
  }
}

/// High-visibility strip listing sensitive items the user must NOT share.
class DoNotShareWarningCard extends StatelessWidget {
  const DoNotShareWarningCard({
    super.key,
    required this.items,
    required this.level,
  });

  final List<String> items;
  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final color = RiskScoreHelper.colorOf(context, level);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: color.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.block_rounded, size: 18, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Do Not Share Until Verified',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final item in items)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield_outlined, size: 14, color: color),
                      const SizedBox(width: 5),
                      Text(
                        item,
                        style: textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Visual horizontal bar chart showing exact risk points contributed per category.
class RiskCategoryBreakdownCard extends StatelessWidget {
  const RiskCategoryBreakdownCard({
    super.key,
    required this.breakdown,
    required this.riskLevel,
  });

  final List<RiskCategoryBreakdown> breakdown;
  final RiskLevel riskLevel;

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final accent = RiskScoreHelper.colorOf(context, riskLevel);
    final maxPoints = breakdown
        .map((e) => e.points)
        .fold<int>(1, (a, b) => a > b ? a : b);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Risk Factor Breakdown', style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Points contributed by each category toward your 0–100 score',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < breakdown.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${breakdown[i].category} (${breakdown[i].flagCount})',
                    style: textTheme.labelMedium,
                  ),
                ),
                Text(
                  '+${breakdown[i].points} pts',
                  style: textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: LinearProgressIndicator(
                value: (breakdown[i].points / maxPoints).clamp(0.08, 1.0),
                minHeight: 7,
                backgroundColor: tokens.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            if (i != breakdown.length - 1)
              const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

/// Interactive safety recommendation checklist users can tick off step by step.
class InteractiveRecommendationChecklist extends StatefulWidget {
  const InteractiveRecommendationChecklist({
    super.key,
    required this.recommendations,
  });

  final List<SafetyRecommendationItem> recommendations;

  @override
  State<InteractiveRecommendationChecklist> createState() =>
      _InteractiveRecommendationChecklistState();
}

class _InteractiveRecommendationChecklistState
    extends State<InteractiveRecommendationChecklist> {
  final Set<String> _checkedIds = {};

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final total = widget.recommendations.length;
    final done = _checkedIds.length;
    final allDone = total > 0 && done == total;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Safety Recommendations',
                  style: textTheme.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: (allDone ? tokens.safeColor : colors.primary)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '$done / $total checked',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: allDone ? tokens.safeColor : colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Tap each step once you complete it to stay protected.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < widget.recommendations.length; i++) ...[
            Builder(
              builder: (context) {
                final item = widget.recommendations[i];
                final checked = _checkedIds.contains(item.id);
                final accent = item.isCritical
                    ? tokens.highRiskColor
                    : colors.primary;

                return Material(
                  color: checked
                      ? tokens.safeContainer.withValues(alpha: 0.55)
                      : tokens.surfaceElevated,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    side: BorderSide(
                      color: checked
                          ? tokens.safeColor.withValues(alpha: 0.35)
                          : tokens.borderColor,
                    ),
                  ),
                  child: CheckboxListTile(
                    value: checked,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _checkedIds.add(item.id);
                        } else {
                          _checkedIds.remove(item.id);
                        }
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: textTheme.titleSmall?.copyWith(
                              decoration: checked
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (item.isCritical && !checked) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              'CRITICAL',
                              style: TextStyle(
                                fontSize: 9.2,
                                fontWeight: FontWeight.w800,
                                color: accent,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      item.detail,
                      style: textTheme.bodySmall,
                    ),
                  ),
                );
              },
            ),
            if (i != widget.recommendations.length - 1)
              const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

/// Interactive offer text inspector highlighting exact phrases that triggered flags.
class HighlightedOfferMessageCard extends StatefulWidget {
  const HighlightedOfferMessageCard({
    super.key,
    required this.description,
    required this.redFlags,
  });

  final String description;
  final List<RedFlag> redFlags;

  @override
  State<HighlightedOfferMessageCard> createState() =>
      _HighlightedOfferMessageCardState();
}

class _HighlightedOfferMessageCardState
    extends State<HighlightedOfferMessageCard> {
  bool _highlightEnabled = true;

  Color _colorForSeverity(BuildContext context, RedFlagSeverity severity) =>
      switch (severity) {
        RedFlagSeverity.low => Theme.of(context).colorScheme.primary,
        RedFlagSeverity.medium => context.tokens.cautionColor,
        RedFlagSeverity.high => context.tokens.highRiskColor,
      };

  Color _bgForSeverity(BuildContext context, RedFlagSeverity severity) =>
      switch (severity) {
        RedFlagSeverity.low => Theme.of(context).colorScheme.primaryContainer,
        RedFlagSeverity.medium => context.tokens.cautionContainer,
        RedFlagSeverity.high => context.tokens.highRiskContainer,
      };

  List<TextSpan> _buildHighlightedSpans(
    BuildContext context,
    TextStyle baseStyle,
  ) {
    final phrases = widget.redFlags
        .where(
          (f) =>
              f.matchedPhrase != null &&
              f.matchedPhrase!.trim().isNotEmpty &&
              !f.matchedPhrase!.startsWith('@') &&
              f.matchedPhrase != 'http://',
        )
        .map((f) => (phrase: f.matchedPhrase!.toLowerCase(), severity: f.severity))
        .toList()
      ..sort((a, b) => b.phrase.length.compareTo(a.phrase.length));

    if (!_highlightEnabled || phrases.isEmpty) {
      return [TextSpan(text: widget.description, style: baseStyle)];
    }

    final text = widget.description;
    final lower = text.toLowerCase();
    final spans = <TextSpan>[];
    var cursor = 0;

    while (cursor < text.length) {
      int bestIndex = -1;
      ({String phrase, RedFlagSeverity severity})? bestMatch;

      for (final candidate in phrases) {
        final found = lower.indexOf(candidate.phrase, cursor);
        if (found != -1 && (bestIndex == -1 || found < bestIndex)) {
          bestIndex = found;
          bestMatch = candidate;
        }
      }

      if (bestIndex == -1 || bestMatch == null) {
        spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
        break;
      }

      if (bestIndex > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, bestIndex),
            style: baseStyle,
          ),
        );
      }

      final matchEnd = bestIndex + bestMatch.phrase.length;
      final accent = _colorForSeverity(context, bestMatch.severity);
      final bg = _bgForSeverity(context, bestMatch.severity);
      spans.add(
        TextSpan(
          text: text.substring(bestIndex, matchEnd),
          style: baseStyle.copyWith(
            color: accent,
            backgroundColor: bg,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      cursor = matchEnd;
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final hasPhrases = widget.redFlags.any(
      (f) =>
          f.matchedPhrase != null &&
          !f.matchedPhrase!.startsWith('@') &&
          f.matchedPhrase != 'http://',
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Offer Text Inspector',
                  style: textTheme.titleSmall,
                ),
              ),
              if (hasPhrases)
                FilterChip(
                  label: const Text('Highlight flags'),
                  selected: _highlightEnabled,
                  onSelected: (selected) =>
                      setState(() => _highlightEnabled = selected),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: tokens.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Text.rich(
              TextSpan(
                children: _buildHighlightedSpans(
                  context,
                  textTheme.bodySmall?.copyWith(
                        height: 1.52,
                        color: Theme.of(context).colorScheme.onSurface,
                      ) ??
                      const TextStyle(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
