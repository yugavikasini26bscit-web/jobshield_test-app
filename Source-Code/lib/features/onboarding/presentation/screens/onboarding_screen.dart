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

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.badge,
    required this.title,
    required this.description,
    required this.accent,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String description;
  final Color accent;
}

/// Modern responsive onboarding experience introducing JobShield's core protection features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await context.read<SettingsController>().completeOnboarding();
    if (!mounted) return;
    final isAuthenticated = context.read<AuthController>().isAuthenticated;
    context.go(isAuthenticated ? AppRoutes.home : AppRoutes.login);
  }

  void _nextSlide(int total) {
    if (_currentIndex >= total - 1) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;

    final slides = [
      _OnboardingSlideData(
        icon: Icons.document_scanner_rounded,
        badge: 'INSTANT SCANNING',
        title: 'Catch job scams\nbefore you reply',
        description:
            'Paste any recruiter email, WhatsApp message, or job link to detect upfront fee requests and phishing signals instantly.',
        accent: colors.primary,
      ),
      _OnboardingSlideData(
        icon: Icons.speed_rounded,
        badge: 'CLEAR RISK SCORE',
        title: 'Understand every\nred flag at a glance',
        description:
            'Get a 0–100 risk gauge with plain-English explanations covering fake domains, urgency traps, and payment scams.',
        accent: tokens.cautionColor,
      ),
      _OnboardingSlideData(
        icon: Icons.lock_outline_rounded,
        badge: '100% PRIVATE & OFFLINE',
        title: 'Your job hunt stays\non your device',
        description:
            'Every scan runs locally without uploading your personal messages. Review saved reports anytime in light or dark mode.',
        accent: tokens.safeColor,
      ),
    ];

    final isLastPage = _currentIndex == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  // Header row with compact brand logo & Skip button
                  Row(
                    children: [
                      const JobShieldLogo(size: 38, showShadow: false),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Text(
                        'JobShield',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _finishOnboarding,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Slides
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: slides.length,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      itemBuilder: (context, index) {
                        final slide = slides[index];
                        return _OnboardingSlideCard(slide: slide);
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Animated page indicator dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(slides.length, (index) {
                      final active = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? colors.primary : tokens.borderColor,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppPrimaryButton(
                    label: isLastPage ? 'Get Started' : 'Continue',
                    icon: isLastPage
                        ? Icons.shield_rounded
                        : Icons.arrow_forward_rounded,
                    onPressed: () => _nextSlide(slides.length),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideCard extends StatelessWidget {
  const _OnboardingSlideCard({required this.slide});

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: slide.accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: slide.accent.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Icon(slide.icon, size: 46, color: slide.accent),
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: slide.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  slide.badge,
                  style: TextStyle(
                    color: slide.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md + 2),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                slide.description,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
