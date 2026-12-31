import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_responsive.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../../domain/repositories/scan_repository.dart';
import '../providers/scan_controller.dart';

/// Responsive job-offer scanner screen with grouped fields and live safety checklist.
class ScanJobScreen extends StatefulWidget {
  const ScanJobScreen({super.key});

  @override
  State<ScanJobScreen> createState() => _ScanJobScreenState();
}

class _ScanJobScreenState extends State<ScanJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _emailController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
    final strictMode = context.watch<SettingsController>().strictDetection;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final useTwoColumns =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.twoColumnForm;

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
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: context.tokens.cautionColor,
                ),
                label: const Text('Try scam sample'),
                onPressed: _fillSuspiciousSample,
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
                Text('Job Offer Message', style: textTheme.titleSmall),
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
                    if (trimmed.length < 20) {
                      return 'Paste at least 20 characters to run an accurate check';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppPrimaryButton(
            label: 'Analyze Job Offer',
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
        AppCard(
          color: colors.primaryContainer.withValues(alpha: 0.42),
          borderColor: colors.primary.withValues(alpha: 0.25),
          padding: const EdgeInsets.all(AppSpacing.lg),
          showShadow: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.privacy_tip_rounded,
                color: colors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strictMode
                          ? 'Strict Detection Active'
                          : 'Standard Detection Active',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'All checks execute locally on your device. No job text leaves this app.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ],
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
              Text('What JobShield Checks', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.md),
              const _CheckItem(
                icon: Icons.payments_outlined,
                label: 'Upfront fees, deposits, or crypto payment asks',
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
                label: 'Premature bank, OTP, or government ID requests',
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
