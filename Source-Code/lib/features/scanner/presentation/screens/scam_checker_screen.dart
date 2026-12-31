import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/risk_score_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../domain/entities/red_flag.dart';
import '../../domain/usecases/specialized_scam_checker.dart';

/// Interactive 3-in-1 checker screen for suspicious payments, fake recruiters,
/// and unrealistic job offers with live warning indicators and red-flag explanations.
class ScamCheckerScreen extends StatefulWidget {
  const ScamCheckerScreen({
    super.key,
    this.initialCategory = CheckerCategory.payment,
  });

  final CheckerCategory initialCategory;

  @override
  State<ScamCheckerScreen> createState() => _ScamCheckerScreenState();
}

class _ScamCheckerScreenState extends State<ScamCheckerScreen> {
  final _checker = const SpecializedScamChecker();
  late CheckerCategory _activeCategory;

  // Payment checker state
  PaymentMethodType _paymentMethod = PaymentMethodType.none;
  final _paymentAmountController = TextEditingController();
  final _paymentMessageController = TextEditingController();
  bool _paymentUrgency = false;

  // Recruiter checker state
  final _recruiterNameController = TextEditingController();
  final _recruiterCompanyController = TextEditingController();
  final _recruiterEmailController = TextEditingController();
  final _recruiterWebsiteController = TextEditingController();
  RecruiterChannel _recruiterChannel = RecruiterChannel.corporateEmail;

  // Offer checker state
  final _offerRoleController = TextEditingController();
  final _offerSalaryController = TextEditingController();
  final _offerHoursController = TextEditingController();
  final _offerMessageController = TextEditingController();
  bool _offerNoInterview = false;
  bool _offerGuaranteedIncome = false;

  @override
  void initState() {
    super.initState();
    _activeCategory = widget.initialCategory;
    for (final controller in _allControllers) {
      controller.addListener(_refresh);
    }
  }

  List<TextEditingController> get _allControllers => [
    _paymentAmountController,
    _paymentMessageController,
    _recruiterNameController,
    _recruiterCompanyController,
    _recruiterEmailController,
    _recruiterWebsiteController,
    _offerRoleController,
    _offerSalaryController,
    _offerHoursController,
    _offerMessageController,
  ];

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final controller in _allControllers) {
      controller.removeListener(_refresh);
      controller.dispose();
    }
    super.dispose();
  }

  void _loadSuspiciousSample() {
    setState(() {
      switch (_activeCategory) {
        case CheckerCategory.payment:
          _paymentMethod = PaymentMethodType.giftCard;
          _paymentAmountController.text = '1500';
          _paymentUrgency = true;
          _paymentMessageController.text =
              'Please pay a refundable registration fee via gift card within 1 hour to confirm onboarding.';
        case CheckerCategory.recruiter:
          _recruiterNameController.text = 'HR Team 2026';
          _recruiterCompanyController.text = 'Microsoft';
          _recruiterEmailController.text = 'careers@ms-fastjobs.xyz';
          _recruiterWebsiteController.text = 'http://bit.ly/ms-quick-hire';
          _recruiterChannel = RecruiterChannel.messagingApp;
        case CheckerCategory.offer:
          _offerRoleController.text = 'Remote Data Assistant';
          _offerSalaryController.text = '\$500/day';
          _offerHoursController.text = '5';
          _offerNoInterview = true;
          _offerGuaranteedIncome = true;
          _offerMessageController.text =
              'No experience required! Easy money with daily payout and work 1 hour from home.';
      }
    });
  }

  void _loadSafeSample() {
    setState(() {
      switch (_activeCategory) {
        case CheckerCategory.payment:
          _paymentMethod = PaymentMethodType.none;
          _paymentAmountController.clear();
          _paymentUrgency = false;
          _paymentMessageController.text =
              'No registration or equipment fees apply. Company provides all onboarding hardware.';
        case CheckerCategory.recruiter:
          _recruiterNameController.text = 'Priya Nair';
          _recruiterCompanyController.text = 'Acme Software Labs';
          _recruiterEmailController.text = 'priya.nair@acmesoftware.com';
          _recruiterWebsiteController.text = 'https://acmesoftware.com/careers';
          _recruiterChannel = RecruiterChannel.corporateEmail;
        case CheckerCategory.offer:
          _offerRoleController.text = 'Junior Mobile Developer';
          _offerSalaryController.text = '\$55,000/year';
          _offerHoursController.text = '40';
          _offerNoInterview = false;
          _offerGuaranteedIncome = false;
          _offerMessageController.text =
              'Structured interview process covering Flutter UI, testing, and code reviews.';
      }
    });
  }

  void _clearActiveTab() {
    setState(() {
      switch (_activeCategory) {
        case CheckerCategory.payment:
          _paymentMethod = PaymentMethodType.none;
          _paymentAmountController.clear();
          _paymentMessageController.clear();
          _paymentUrgency = false;
        case CheckerCategory.recruiter:
          _recruiterNameController.clear();
          _recruiterCompanyController.clear();
          _recruiterEmailController.clear();
          _recruiterWebsiteController.clear();
          _recruiterChannel = RecruiterChannel.corporateEmail;
        case CheckerCategory.offer:
          _offerRoleController.clear();
          _offerSalaryController.clear();
          _offerHoursController.clear();
          _offerMessageController.clear();
          _offerNoInterview = false;
          _offerGuaranteedIncome = false;
      }
    });
  }

  SpecializedCheckResult _evaluateActive() => switch (_activeCategory) {
    CheckerCategory.payment => _checker.checkPayment(
      PaymentCheckInput(
        paymentMethod: _paymentMethod,
        amountRequested: _paymentAmountController.text,
        messageText: _paymentMessageController.text,
        hasUrgency: _paymentUrgency,
      ),
    ),
    CheckerCategory.recruiter => _checker.checkRecruiter(
      RecruiterCheckInput(
        recruiterName: _recruiterNameController.text,
        companyName: _recruiterCompanyController.text,
        recruiterEmail: _recruiterEmailController.text,
        companyWebsite: _recruiterWebsiteController.text,
        channel: _recruiterChannel,
      ),
    ),
    CheckerCategory.offer => _checker.checkOffer(
      OfferCheckInput(
        roleTitle: _offerRoleController.text,
        offeredSalary: _offerSalaryController.text,
        hoursPerWeek: _offerHoursController.text,
        messageText: _offerMessageController.text,
        noInterview: _offerNoInterview,
        guaranteedIncome: _offerGuaranteedIncome,
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final result = _evaluateActive();
    final useTwoColumns =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.twoColumnForm;
    final tokens = context.tokens;

    final formSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ActionChip(
              avatar: Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: tokens.highRiskColor,
              ),
              label: const Text('Try suspicious sample'),
              onPressed: _loadSuspiciousSample,
            ),
            ActionChip(
              avatar: Icon(
                Icons.verified_user_outlined,
                size: 16,
                color: tokens.safeColor,
              ),
              label: const Text('Try safe sample'),
              onPressed: _loadSafeSample,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        switch (_activeCategory) {
          CheckerCategory.payment => _buildPaymentForm(context),
          CheckerCategory.recruiter => _buildRecruiterForm(context),
          CheckerCategory.offer => _buildOfferForm(context),
        },
      ],
    );

    final resultSection = _CheckerResultPanel(result: result);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scam Checkers'),
        actions: [
          TextButton.icon(
            onPressed: _clearActiveTab,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Clear'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<CheckerCategory>(
                  segments: const [
                    ButtonSegment(
                      value: CheckerCategory.payment,
                      label: Text('Payments'),
                      icon: Icon(Icons.payments_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: CheckerCategory.recruiter,
                      label: Text('Recruiter'),
                      icon: Icon(Icons.person_search_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: CheckerCategory.offer,
                      label: Text('Offer'),
                      icon: Icon(Icons.trending_up_rounded, size: 18),
                    ),
                  ],
                  selected: {_activeCategory},
                  onSelectionChanged: (selection) {
                    setState(() => _activeCategory = selection.first);
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                if (useTwoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: formSection),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(flex: 5, child: resultSection),
                    ],
                  )
                else ...[
                  formSection,
                  const SizedBox(height: AppSpacing.xl),
                  resultSection,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Suspicious Payment Checker', style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Check fees, deposits, gift card requests, or check-cashing asks.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<PaymentMethodType>(
            key: ValueKey('payment_method_$_paymentMethod'),
            initialValue: _paymentMethod,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Payment method requested',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            ),
            items: [
              for (final method in PaymentMethodType.values)
                DropdownMenuItem(value: method, child: Text(method.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _paymentMethod = value);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _paymentAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount requested (optional)',
              hintText: 'e.g. 500 or 1500',
              prefixIcon: Icon(Icons.currency_exchange_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Urgent deadline ("pay today")',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: _paymentUrgency,
              onChanged: (value) => setState(() => _paymentUrgency = value),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _paymentMessageController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Payment message or note',
              hintText: 'Paste what the sender said about fees or deposits...',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecruiterForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fake Recruiter Checker', style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Spot personal domains, company mismatches, and risky chat channels.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recruiterNameController,
            decoration: const InputDecoration(
              labelText: 'Recruiter name',
              hintText: 'e.g. Priya Nair or HR Team 2026',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recruiterCompanyController,
            decoration: const InputDecoration(
              labelText: 'Claimed company name',
              hintText: 'e.g. Acme Software Labs',
              prefixIcon: Icon(Icons.business_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recruiterEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Recruiter email',
              hintText: 'name@company.com',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _recruiterWebsiteController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Company website or job URL',
              hintText: 'https://company.com/careers',
              prefixIcon: Icon(Icons.link_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<RecruiterChannel>(
            key: ValueKey('recruiter_channel_$_recruiterChannel'),
            initialValue: _recruiterChannel,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Primary contact channel',
              prefixIcon: Icon(Icons.forum_outlined),
            ),
            items: [
              for (final channel in RecruiterChannel.values)
                DropdownMenuItem(value: channel, child: Text(channel.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _recruiterChannel = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfferForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Unrealistic Offer Checker', style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Evaluate suspicious pay promises, minimal hours, and skipped interviews.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _offerRoleController,
            decoration: const InputDecoration(
              labelText: 'Role title',
              hintText: 'e.g. Remote Data Entry',
              prefixIcon: Icon(Icons.work_outline_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _offerSalaryController,
            decoration: const InputDecoration(
              labelText: 'Offered pay / salary claim',
              hintText: 'e.g. \$500/day or \$55,000/year',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _offerHoursController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Expected hours per week',
              hintText: 'e.g. 5 or 40',
              prefixIcon: Icon(Icons.schedule_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: Colors.transparent,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Instant offer with no interview',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _offerNoInterview,
                  onChanged: (value) =>
                      setState(() => _offerNoInterview = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Promises guaranteed easy income',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _offerGuaranteedIncome,
                  onChanged: (value) =>
                      setState(() => _offerGuaranteedIncome = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _offerMessageController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Offer description or promise',
              hintText: 'Paste compensation claims or perks...',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckerResultPanel extends StatelessWidget {
  const _CheckerResultPanel({required this.result});

  final SpecializedCheckResult result;

  @override
  Widget build(BuildContext context) {
    final color = RiskScoreHelper.colorOf(context, result.riskLevel);
    final bg = RiskScoreHelper.containerColorOf(context, result.riskLevel);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: color.withValues(alpha: 0.40), width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(RiskScoreHelper.icon(result.riskLevel), color: color),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Warning Indicator',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                    style: textTheme.displaySmall?.copyWith(
                      color: color,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '/ 100 risk score',
                      style: textTheme.labelMedium?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: LinearProgressIndicator(
                  value: (result.riskScore / 100).clamp(0.03, 1.0),
                  minHeight: 8,
                  backgroundColor: colors.surface.withValues(alpha: 0.55),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                result.warningHeadline,
                style: textTheme.titleSmall?.copyWith(color: color),
              ),
              const SizedBox(height: 4),
              Text(
                result.summaryExplanation,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurface,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppSectionHeader(
          title: 'Identified Red Flags (${result.findings.length})',
          subtitle: result.findings.isEmpty
              ? 'Clean check based on the entered details'
              : 'Clear explanation and safety tip for every warning',
        ),
        const SizedBox(height: AppSpacing.md),
        if (result.findings.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: context.tokens.safeColor),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'No red flags identified yet. Try entering suspicious details or tapping "Try suspicious sample" to see explanations.',
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < result.findings.length; i++) ...[
            _FindingCard(finding: result.findings[i]),
            if (i != result.findings.length - 1)
              const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}

class _FindingCard extends StatelessWidget {
  const _FindingCard({required this.finding});

  final CheckerFinding finding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final accent = switch (finding.severity) {
      RedFlagSeverity.low => colors.primary,
      RedFlagSeverity.medium => tokens.cautionColor,
      RedFlagSeverity.high => tokens.highRiskColor,
    };
    final bg = switch (finding.severity) {
      RedFlagSeverity.low => colors.primaryContainer,
      RedFlagSeverity.medium => tokens.cautionContainer,
      RedFlagSeverity.high => tokens.highRiskContainer,
    };
    final severityLabel = switch (finding.severity) {
      RedFlagSeverity.low => 'LOW',
      RedFlagSeverity.medium => 'MEDIUM',
      RedFlagSeverity.high => 'HIGH',
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: accent.withValues(alpha: 0.30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(finding.title, style: textTheme.titleSmall),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '$severityLabel · +${finding.weight}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accent,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          if (finding.matchedSignal != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: tokens.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Signal: "${finding.matchedSignal}"',
                style: textTheme.labelSmall?.copyWith(color: accent),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            finding.explanation,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: colors.secondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  finding.recommendation,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
