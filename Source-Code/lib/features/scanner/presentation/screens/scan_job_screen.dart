import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../../data/datasources/heuristic_scam_analyzer.dart';
import '../../domain/entities/job_scan_result.dart';
import '../../domain/repositories/scan_repository.dart';
import '../providers/scan_controller.dart';
import '../widgets/assessment_widgets.dart';

/// Responsive interactive job-offer scanner with live risk preview, sample presets,
/// strict-mode toggle, and offline warning checklist.
class ScanJobScreen extends StatefulWidget {
  const ScanJobScreen({super.key});

  @override
  State<ScanJobScreen> createState() => _ScanJobScreenState();
}

class _ScanJobScreenState extends State<ScanJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _analyzer = const HeuristicScamAnalyzer();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _emailController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onInputChanged);
    _emailController.addListener(_onInputChanged);
    _urlController.addListener(_onInputChanged);
    _descriptionController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onInputChanged);
    _emailController.removeListener(_onInputChanged);
    _urlController.removeListener(_onInputChanged);
    _descriptionController.removeListener(_onInputChanged);
    _titleController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  JobScanResult? _buildLivePreview(bool strictMode) {
    final description = _descriptionController.text.trim();
    if (description.length < AppConstants.minDescriptionLength) return null;
    return _analyzer.analyze(
      ScanRequest(
        jobTitle: _titleController.text.trim().isEmpty
            ? 'Untitled Offer'
            : _titleController.text.trim(),
        companyName: _companyController.text.trim().isEmpty
            ? 'Unknown Company'
            : _companyController.text.trim(),
        description: description,
        recruiterEmail: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        sourceUrl: _urlController.text.trim().isEmpty
            ? null
            : _urlController.text.trim(),
        strictMode: strictMode,
      ),
    );
  }

  void _fillSuspiciousSample() {
    _titleController.text = 'Remote Data Entry Specialist';
    _companyController.text = 'Global FastHire LLC';
    _emailController.text = 'hr.fasthire2026@gmail.com';
    _urlController.text = 'http://bit.ly/instant-job-offer';
    _descriptionController.text =
        'Urgent hiring! No experience required. Earn \$500 a day working 1 hour from home. '
        'Contact on WhatsApp or Telegram for an instant offer. A refundable registration fee is '
        'required before onboarding and you must share bank account details.';
  }

  void _fillCautionSample() {
    _titleController.text = 'Part-Time Marketing Coordinator';
    _companyController.text = 'BrightGrowth Media';
    _emailController.text = 'recruiter.brightgrowth@gmail.com';
    _urlController.text = 'https://tinyurl.com/bg-marketing-role';
    _descriptionController.text =
        'Urgent hiring for a remote marketing assistant to schedule social media posts and support weekly campaigns. Reply quickly to confirm your slot.';
  }

  void _fillSafeSample() {
    _titleController.text = 'Junior Flutter Developer';
    _companyController.text = 'Acme Software Labs';
    _emailController.text = 'careers@acmesoftware.com';
    _urlController.text = 'https://careers.acmesoftware.com/roles/flutter-dev';
    _descriptionController.text =
        'We are looking for a Junior Flutter Developer to work alongside our mobile product team. '
        'Responsibilities include building clean UI components, writing unit and widget tests, '
        'participating in code reviews, and collaborating on quarterly releases.';
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _companyController.clear();
    _emailController.clear();
    _urlController.clear();
    _descriptionController.clear();
    context.read<ScanController>().clearError();
  }

  Future<void> _submitScan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final scanController = context.read<ScanController>();
    final strictMode = context.read<SettingsController>().strictDetection;

    final result = await scanController.scanOffer(
      ScanRequest(
        jobTitle: _titleController.text,
        companyName: _companyController.text,
        description: _descriptionController.text,
        recruiterEmail: _emailController.text,
        sourceUrl: _urlController.text,
        strictMode: strictMode,
      ),
    );

    if (!mounted) return;
    if (result != null) {
      await context.push(
        AppRoutes.scanResultPath(result.id),
        extra: result,
      );
    } else if (scanController.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(scanController.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanController = context.watch<ScanController>();
    final settings = context.watch<SettingsController>();
    final strictMode = settings.strictDetection;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final useTwoColumns =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.twoColumnForm;
    final descLength = _descriptionController.text.trim().length;
    final livePreview = _buildLivePreview(strictMode);

    final formContent = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ActionChip(
                avatar: Icon(
                  Icons.gpp_bad_outlined,
                  size: 16,
                  color: context.tokens.highRiskColor,
                ),
                label: const Text('Try scam sample'),
                onPressed: _fillSuspiciousSample,
              ),
              ActionChip(
                avatar: Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: context.tokens.cautionColor,
                ),
                label: const Text('Try caution sample'),
                onPressed: _fillCautionSample,
              ),
              ActionChip(
                avatar: Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: context.tokens.safeColor,
                ),
                label: const Text('Try safe sample'),
                onPressed: _fillSafeSample,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Role & Company', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Job title *',
                    hintText: 'e.g. Junior Flutter Developer',
                    prefixIcon: Icon(Icons.work_outline_rounded),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter a job title'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _companyController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Company name *',
                    hintText: 'e.g. Acme Technologies',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter a company name'
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sender Details (Optional)', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Recruiter email',
                    hintText: 'recruiter@company.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Application link',
                    hintText: 'https://careers.company.com/job',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Job Offer Message',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      descLength >= AppConstants.minDescriptionLength
                          ? 'Ready to analyze'
                          : '$descLength / ${AppConstants.minDescriptionLength} min',
                      style: textTheme.labelSmall?.copyWith(
                        color: descLength >= AppConstants.minDescriptionLength
                            ? context.tokens.safeColor
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 5,
                  maxLines: 9,
                  decoration: const InputDecoration(
                    labelText: 'Paste email, SMS, or job post *',
                    hintText:
                        'Paste the full offer text so JobShield can inspect red flags...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.length < AppConstants.minDescriptionLength) {
                      return 'Paste at least ${AppConstants.minDescriptionLength} characters to run an accurate check';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppPrimaryButton(
            label: 'Generate Full Risk Report',
            icon: Icons.shield_rounded,
            isLoading: scanController.isScanning,
            onPressed: _submitScan,
          ),
        ],
      ),
    );

    final sidebarInfo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LiveRiskPreviewCard(
          previewResult: livePreview,
          charCount: descLength,
          minChars: AppConstants.minDescriptionLength,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: EdgeInsets.zero,
          color: colors.primaryContainer.withValues(alpha: 0.36),
          borderColor: colors.primary.withValues(alpha: 0.25),
          showShadow: false,
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            borderRadius: AppRadii.cardBorderRadius,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 4,
              ),
              secondary: Icon(
                Icons.privacy_tip_rounded,
                color: colors.primary,
                size: 22,
              ),
              title: Text(
                'Strict Detection Mode',
                style: textTheme.titleSmall?.copyWith(color: colors.primary),
              ),
              subtitle: Text(
                strictMode
                    ? 'Active · Higher scrutiny on free emails & brief posts'
                    : 'Standard · Balanced offline heuristic checks',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
              ),
              value: strictMode,
              onChanged: settings.setStrictDetection,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What JobShield Checks', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.md),
              const _CheckItem(
                icon: Icons.payments_outlined,
                label: 'Upfront fees, deposits, check scams, or crypto asks',
              ),
              const _CheckItem(
                icon: Icons.task_alt_rounded,
                label: 'Prepaid task, video-liking, or app-rating scams',
              ),
              const _CheckItem(
                icon: Icons.forum_outlined,
                label: 'Telegram, WhatsApp, or instant text interviews',
              ),
              const _CheckItem(
                icon: Icons.alternate_email_rounded,
                label: 'Personal email domains claiming to be recruiters',
              ),
              const _CheckItem(
                icon: Icons.link_off_rounded,
                label: 'Insecure HTTP or shortened application URLs',
              ),
              const _CheckItem(
                icon: Icons.password_rounded,
                label: 'Premature bank, CVV, OTP, or government ID requests',
              ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Job Offer'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.checker),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Checkers'),
          ),
          TextButton.icon(
            onPressed: _clearForm,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Clear'),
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
                      Expanded(flex: 3, child: formContent),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(flex: 2, child: sidebarInfo),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      sidebarInfo,
                      const SizedBox(height: AppSpacing.lg),
                      formContent,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  const _CheckItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: colors.secondary),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
