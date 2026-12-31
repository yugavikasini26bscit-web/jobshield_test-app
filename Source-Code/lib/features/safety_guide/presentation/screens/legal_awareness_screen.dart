import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../data/repositories/legal_awareness_repository.dart';
import '../../domain/entities/legal_awareness_item.dart';

/// Simple, accessible legal awareness screen covering employment fraud &
/// cybercrime under Indian law, official references, and interactive reporting steps.
class LegalAwarenessScreen extends StatefulWidget {
  const LegalAwarenessScreen({super.key});

  @override
  State<LegalAwarenessScreen> createState() => _LegalAwarenessScreenState();
}

class _LegalAwarenessScreenState extends State<LegalAwarenessScreen> {
  final Set<String> _completedSteps = {};

  Future<void> _copyToClipboard(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<LegalAwarenessRepository>();
    final laws = repo.getIndianLaws();
    final channels = repo.getOfficialChannels();
    final steps = repo.getReportingSteps();

    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppBreakpoints.isWide(context);

    final heroCard = Container(
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tokens.heroGradient,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: tokens.heroGradient.first.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.balance_rounded, size: 14, color: Colors.white),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'INDIA LEGAL AWARENESS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Know your rights against\nemployment fraud',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              height: 1.18,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'If a fake recruiter demands money or misuses your documents, Indian law protects you. Call 1930 immediately for financial fraud or file a report at cybercrime.gov.in.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: () => _copyToClipboard('1930', 'Helpline'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brandNavy,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                icon: const Icon(Icons.phone_in_talk_rounded, size: 17),
                label: const Text('Copy 1930 Helpline'),
              ),
              OutlinedButton.icon(
                onPressed: () => _copyToClipboard(
                  'https://cybercrime.gov.in',
                  'Portal URL',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.36)),
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: const Text('Copy cybercrime.gov.in'),
              ),
            ],
          ),
        ],
      ),
    );

    final lawsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'Relevant Indian Laws',
          subtitle: 'Simple overview of key BNS 2023 & IT Act 2000 provisions',
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < laws.length; i++) ...[
          _LawCard(law: laws[i]),
          if (i != laws.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );

    final reportingStepsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: 'How to Report Fraud',
          subtitle:
              '${_completedSteps.length} of ${steps.length} steps checked off',
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                _ReportingStepTile(
                  step: steps[i],
                  checked: _completedSteps.contains(steps[i].id),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _completedSteps.add(steps[i].id);
                      } else {
                        _completedSteps.remove(steps[i].id);
                      }
                    });
                  },
                ),
                if (i != steps.length - 1) const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );

    final channelsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          title: 'Official References & Portals',
          subtitle: 'Tap copy to save any official helpline or government URL',
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < channels.length; i++) ...[
          _ChannelCard(
            channel: channels[i],
            onCopy: () => _copyToClipboard(
              channels[i].contactValue,
              channels[i].name,
            ),
          ),
          if (i != channels.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );

    final disclaimerCard = AppCard(
      color: tokens.cautionContainer.withValues(alpha: 0.65),
      borderColor: tokens.cautionColor.withValues(alpha: 0.30),
      showShadow: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: tokens.cautionColor,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Educational Disclaimer',
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.cautionColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  repo.disclaimer,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Legal Awareness & Reporting')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heroCard,
                const SizedBox(height: AppSpacing.xxl),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            lawsSection,
                            const SizedBox(height: AppSpacing.xxl),
                            disclaimerCard,
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            reportingStepsSection,
                            const SizedBox(height: AppSpacing.xxl),
                            channelsSection,
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  reportingStepsSection,
                  const SizedBox(height: AppSpacing.xxl),
                  lawsSection,
                  const SizedBox(height: AppSpacing.xxl),
                  channelsSection,
                  const SizedBox(height: AppSpacing.xxl),
                  disclaimerCard,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LawCard extends StatelessWidget {
  const _LawCard({required this.law});

  final LegalReference law;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  law.section,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Text(
                law.actName,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(law.title, style: textTheme.titleSmall),
          if (law.legacyReference != null) ...[
            const SizedBox(height: 2),
            Text(
              law.legacyReference!,
              style: textTheme.labelSmall?.copyWith(
                color: colors.secondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.0,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            law.plainSummary,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurface,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: tokens.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Text(
              'Example: ${law.jobScamExample}',
              style: textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.0,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportingStepTile extends StatelessWidget {
  const _ReportingStepTile({
    required this.step,
    required this.checked,
    required this.onChanged,
  });

  final ReportingStep step;
  final bool checked;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        title: Text(
          '${step.stepNumber}. ${step.title}',
          style: textTheme.titleSmall?.copyWith(
            color: colors.onSurface,
            decoration: checked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          step.detail,
          style: textTheme.bodySmall,
        ),
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.channel,
    required this.onCopy,
  });

  final ReportingChannel channel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final accent = channel.isEmergency ? tokens.highRiskColor : colors.primary;
    final bg = channel.isEmergency
        ? tokens.highRiskContainer
        : colors.primaryContainer;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: channel.isEmergency
          ? accent.withValues(alpha: 0.30)
          : tokens.borderColor,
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
            child: Icon(
              channel.isEmergency
                  ? Icons.support_agent_rounded
                  : Icons.account_balance_rounded,
              size: 20,
              color: accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(channel.name, style: textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  channel.contactValue,
                  style: textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  channel.description,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy ${channel.name}',
            onPressed: onCopy,
            icon: Icon(Icons.copy_rounded, size: 18, color: accent),
          ),
        ],
      ),
    );
  }
}
