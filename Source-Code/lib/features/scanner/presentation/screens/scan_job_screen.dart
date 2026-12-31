import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../../domain/repositories/scan_repository.dart';
import '../providers/scan_controller.dart';

/// Input screen allowing users to submit a job offer for heuristic scam scanning.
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Job Offer'),
        actions: [
          TextButton(
            onPressed: _clearForm,
            child: const Text('Clear'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              AppCard(
                color: colors.primaryContainer.withValues(alpha: 0.35),
                padding: const EdgeInsets.all(AppSpacing.md + 2),
                child: Row(
                  children: [
                    Icon(
                      Icons.privacy_tip_outlined,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        strictMode
                            ? 'Strict detection is ON. Scans stay private on this device.'
                            : 'Standard detection is ON. Scans stay private on this device.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.science_outlined, size: 16),
                    label: const Text('Try scam sample'),
                    onPressed: _fillSuspiciousSample,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Job title *',
                  hintText: 'e.g. Junior Flutter Developer',
                  prefixIcon: Icon(Icons.work_outline_rounded),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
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
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'Enter a company name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Recruiter email (optional)',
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
                  labelText: 'Application link (optional)',
                  hintText: 'https://careers.company.com/job',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                minLines: 5,
                maxLines: 9,
                decoration: const InputDecoration(
                  labelText: 'Job message or description *',
                  hintText:
                      'Paste the email, WhatsApp message, or job posting text here...',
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
              const SizedBox(height: AppSpacing.xxl),
              AppPrimaryButton(
                label: 'Analyze Job Offer',
                icon: Icons.shield_rounded,
                isLoading: scanController.isScanning,
                onPressed: _submitScan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
