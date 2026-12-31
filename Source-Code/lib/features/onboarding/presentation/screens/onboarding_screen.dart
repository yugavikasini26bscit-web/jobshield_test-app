import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/job_shield_logo.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../safety_guide/presentation/providers/settings_controller.dart';
import '../widgets/onboarding_illustrations.dart';

/// Interactive 5-step onboarding explaining JobShield's objectives, scam
/// detection, risk scoring, core toolkit features, and offline privacy controls.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentIndex = 0;

  // Interactive slide state
  final Set<String> _selectedGoals = {'Internships'};
  bool _goalsInitialized = false;
  bool _previewScamSample = true;
  int _selectedRiskZone = 2; // 0 = Safe, 1 = Caution, 2 = High Risk
  int _selectedFeatureIndex = 0; // 0 = Scanner, 1 = History, 2 = Guide, 3 = Dashboard
  bool _isExiting = false;

  static const int _totalSlides = 5;
  static const List<String> _goalOptions = [
    'Internships',
    'Full-time Roles',
    'Remote Work',
    'Freelance',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_goalsInitialized) {
      final savedGoals = context.read<SettingsController>().onboardingGoals;
      if (savedGoals.isNotEmpty) {
        _selectedGoals
          ..clear()
          ..addAll(savedGoals);
      }
      _goalsInitialized = true;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isExiting) return;
    _isExiting = true;
    await context.read<SettingsController>().completeOnboarding(
      selectedGoals: _selectedGoals,
    );
    if (!mounted) return;
    final isAuthenticated = context.read<AuthController>().isAuthenticated;
    context.go(isAuthenticated ? AppRoutes.home : AppRoutes.login);
  }

  Future<void> _skipOnboarding() async {
    if (_isExiting) return;
    _isExiting = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    await context.read<SettingsController>().skipOnboarding(
      selectedGoals: _selectedGoals,
    );
    if (!mounted) return;
    final isAuthenticated = context.read<AuthController>().isAuthenticated;
    context.go(isAuthenticated ? AppRoutes.home : AppRoutes.login);
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Onboarding skipped. Replay anytime from Settings.'),
      ),
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index.clamp(0, _totalSlides - 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _nextSlide() {
    if (_currentIndex >= _totalSlides - 1) {
      _completeOnboarding();
      return;
    }
    _goToPage(_currentIndex + 1);
  }

  void _previousSlide() {
    if (_currentIndex <= 0) return;
    _goToPage(_currentIndex - 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final settings = context.watch<SettingsController>();
    final isLastPage = _currentIndex == _totalSlides - 1;
    final progress = (_currentIndex + 1) / _totalSlides;

    final riskZones = [
      (
        label: 'Safe',
        score: 12,
        range: '0–29',
        color: tokens.safeColor,
        tip: 'No major red flags found. Still confirm the official careers URL.',
      ),
      (
        label: 'Caution',
        score: 48,
        range: '30–59',
        color: tokens.cautionColor,
        tip: 'Verify the recruiter domain and never send payment or ID scans.',
      ),
      (
        label: 'High Risk',
        score: 88,
        range: '60–100',
        color: tokens.highRiskColor,
        tip: 'Strong scam signals detected. Stop replying and report the sender.',
      ),
    ];
    final currentZone = riskZones[_selectedRiskZone];

    final featureItems = [
      (
        label: 'Scanner',
        title: 'Instant Message Scanner',
        summary:
            'Paste any email, SMS, or job listing to flag fees, off-platform interviews, urgency tactics, and risky domains.',
        icon: Icons.document_scanner_rounded,
        color: colors.primary,
      ),
      (
        label: 'History',
        title: 'Searchable Scan History',
        summary:
            'Review past assessments offline anytime, filter by Flagged or Safe, and delete old reports with one tap.',
        icon: Icons.history_rounded,
        color: colors.secondary,
      ),
      (
        label: 'Guide',
        title: 'Actionable Safety Guide',
        summary:
            'Follow practical checklists to verify employers, protect your identity, and spot phishing interview flows.',
        icon: Icons.menu_book_rounded,
        color: tokens.cautionColor,
      ),
      (
        label: 'Dashboard',
        title: 'Security Overview',
        summary:
            'Track total scans, flagged offers, and verified safe checks in a clean, adaptive dashboard.',
        icon: Icons.dashboard_rounded,
        color: tokens.safeColor,
      ),
    ];
    final currentFeature = featureItems[_selectedFeatureIndex];

    final slides = <Widget>[
      // Slide 1: Objective & Goal Selector
      _SlideShell(
        badge: 'JOBSHIELD OBJECTIVE',
        badgeColor: colors.primary,
        illustration: ShieldMissionIllustration(
          goalCount: _selectedGoals.length,
        ),
        title: 'Protect your career\nfrom fake job offers',
        description:
            'JobShield empowers students and job seekers to verify suspicious messages before sharing money, documents, or personal data.',
        interactiveContent: Column(
          children: [
            Text(
              'What opportunities are you exploring?',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                for (final goal in _goalOptions)
                  FilterChip(
                    label: Text(goal),
                    selected: _selectedGoals.contains(goal),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedGoals.add(goal);
                        } else if (_selectedGoals.length > 1) {
                          _selectedGoals.remove(goal);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Text(
              'Saved locally to tailor your JobShield experience.',
              textAlign: TextAlign.center,
              style: textTheme.labelSmall,
            ),
          ],
        ),
      ),

      // Slide 2: Interactive Scam vs Safe Demo
      _SlideShell(
        badge: 'SMART DETECTION',
        badgeColor: _previewScamSample ? tokens.highRiskColor : tokens.safeColor,
        illustration: ScamDetectionIllustration(showScam: _previewScamSample),
        title: 'Try instant red flag\ndetection live',
        description:
            'Toggle between a real-world scam message and a legitimate corporate offer to preview how JobShield highlights risky signals.',
        interactiveContent: Column(
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Scam Offer'),
                  icon: Icon(Icons.warning_amber_rounded, size: 17),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Safe Offer'),
                  icon: Icon(Icons.verified_user_outlined, size: 17),
                ),
              ],
              selected: {_previewScamSample},
              onSelectionChanged: (selection) {
                setState(() => _previewScamSample = selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Text(
              _previewScamSample
                  ? 'Flags upfront fee request, personal Gmail, and Telegram chat.'
                  : 'Matches official domain, clear role scope, and no fee asks.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),

      // Slide 3: Interactive Risk Score Explorer
      _SlideShell(
        badge: 'CLEAR RISK SCORING',
        badgeColor: currentZone.color,
        illustration: RiskMeterIllustration(
          score: currentZone.score,
          accentColor: currentZone.color,
          label: currentZone.label,
        ),
        title: 'Every offer gets a\n0–100 safety score',
        description:
            'Tap a risk zone below to see how JobShield translates complex warning signs into clear next steps.',
        interactiveContent: Column(
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < riskZones.length; i++)
                  ChoiceChip(
                    label: Text('${riskZones[i].label} (${riskZones[i].range})'),
                    selected: _selectedRiskZone == i,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedRiskZone = i),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: currentZone.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: currentZone.color.withValues(alpha: 0.28),
                ),
              ),
              child: Text(
                currentZone.tip,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: currentZone.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),

      // Slide 4: Interactive Core Features Toolkit
      _SlideShell(
        badge: 'BUILT-IN TOOLKIT',
        badgeColor: currentFeature.color,
        illustration: ToolkitFeaturesIllustration(
          activeIndex: _selectedFeatureIndex,
        ),
        title: 'Everything you need\nto apply safely',
        description:
            'Explore the four core JobShield tools built to support every step of your job search.',
        interactiveContent: Column(
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < featureItems.length; i++)
                  ChoiceChip(
                    avatar: Icon(
                      featureItems[i].icon,
                      size: 16,
                      color: _selectedFeatureIndex == i
                          ? featureItems[i].color
                          : colors.onSurfaceVariant,
                    ),
                    label: Text(featureItems[i].label),
                    selected: _selectedFeatureIndex == i,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _selectedFeatureIndex = i),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: currentFeature.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: currentFeature.color.withValues(alpha: 0.24),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    currentFeature.title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      color: currentFeature.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentFeature.summary,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Slide 5: Offline Privacy & Live Strict Mode Toggle
      _SlideShell(
        badge: 'PRIVATE & OFFLINE FIRST',
        badgeColor: settings.strictDetection ? tokens.safeColor : colors.primary,
        illustration: PrivacyVaultIllustration(
          strictEnabled: settings.strictDetection,
        ),
        title: 'Your data stays\nstrictly on this device',
        description:
            'Every scan and saved report runs offline without uploading private recruiter messages. Choose your default protection level below.',
        interactiveContent: Column(
          children: [
            Material(
              color: tokens.surfaceElevated,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                side: BorderSide(color: tokens.borderColor),
              ),
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 2,
                ),
                title: Text(
                  'Enable Strict Detection',
                  style: textTheme.titleSmall,
                ),
                subtitle: Text(
                  'Extra checks on free emails & brief posts',
                  style: textTheme.labelSmall,
                ),
                value: settings.strictDetection,
                onChanged: settings.setStrictDetection,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.center,
              children: [
                _PrivacyMiniChip(
                  icon: Icons.wifi_off_rounded,
                  label: '100% Offline',
                ),
                _PrivacyMiniChip(
                  icon: Icons.cloud_off_rounded,
                  label: 'Zero Cloud Upload',
                ),
                _PrivacyMiniChip(
                  icon: Icons.lock_outline_rounded,
                  label: 'Local Vault',
                ),
              ],
            ),
          ],
        ),
      ),
    ];

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): _nextSlide,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previousSlide,
        const SingleActivator(LogicalKeyboardKey.escape): _skipOnboarding,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Column(
                    children: [
                      // Top header with brand mark, step counter, and Skip
                      Row(
                        children: [
                          const JobShieldLogo(size: 36, showShadow: false),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Text(
                            'JobShield',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.surfaceElevated,
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              '${_currentIndex + 1} / $_totalSlides',
                              style: textTheme.labelSmall,
                            ),
                          ),
                          const Spacer(),
                          Semantics(
                            button: true,
                            label: 'Skip onboarding',
                            child: TextButton(
                              onPressed: _skipOnboarding,
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // Smooth top progress indicator
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.2, end: progress),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 3.5,
                              backgroundColor: tokens.surfaceElevated,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.primary,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Interactive PageView with subtle scroll scale
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: slides.length,
                          onPageChanged: (index) {
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                double scale = 1.0;
                                if (_pageController.position.haveDimensions) {
                                  final page =
                                      _pageController.page ??
                                      _currentIndex.toDouble();
                                  scale = (1 - (page - index).abs() * 0.04)
                                      .clamp(0.96, 1.0);
                                }
                                return Transform.scale(
                                  scale: scale,
                                  child: child,
                                );
                              },
                              child: slides[index],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Tappable progress indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_totalSlides, (index) {
                          final active = index == _currentIndex;
                          return Semantics(
                            button: true,
                            selected: active,
                            label:
                                'Go to step ${index + 1} of $_totalSlides',
                            child: GestureDetector(
                              onTap: () => _goToPage(index),
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                  width: active ? 28 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? colors.primary
                                        : tokens.borderColor,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Bottom navigation buttons
                      Row(
                        children: [
                          if (_currentIndex > 0) ...[
                            SizedBox(
                              width: 108,
                              child: OutlinedButton.icon(
                                onPressed: _previousSlide,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                ),
                                label: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            child: AppPrimaryButton(
                              label: isLastPage ? 'Get Started' : 'Continue',
                              icon: isLastPage
                                  ? Icons.shield_rounded
                                  : Icons.arrow_forward_rounded,
                              onPressed: _nextSlide,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideShell extends StatelessWidget {
  const _SlideShell({
    required this.badge,
    required this.badgeColor,
    required this.illustration,
    required this.title,
    required this.description,
    required this.interactiveContent,
  });

  final String badge;
  final Color badgeColor;
  final Widget illustration;
  final String title;
  final String description;
  final Widget interactiveContent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg + 2,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration,
              const SizedBox(height: AppSpacing.md + 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                description,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.44,
                ),
              ),
              const SizedBox(height: AppSpacing.md + 4),
              interactiveContent,
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyMiniChip extends StatelessWidget {
  const _PrivacyMiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: tokens.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
