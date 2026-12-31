import '../../domain/entities/safety_tip.dart';

/// Provides curated offline safety guides for identifying job scams.
class SafetyGuideRepository {
  const SafetyGuideRepository();

  List<SafetyTip> getTips() => const [
    SafetyTip(
      id: 'verify_employer',
      category: 'Verification',
      title: 'Verify the company and recruiter',
      summary:
          'Always cross-check job openings on the organization’s official careers portal before replying.',
      checklist: [
        'Search the company name alongside words like "scam" or "fake job".',
        'Confirm the recruiter’s email uses the official corporate domain.',
        'Check LinkedIn for consistent employee history and activity.',
      ],
    ),
    SafetyTip(
      id: 'never_pay_fees',
      category: 'Payments',
      title: 'Never pay upfront fees',
      summary:
          'Real employers absorb hiring, onboarding, background-check, and laptop costs.',
      checklist: [
        'Decline requests for registration, training, or security deposits.',
        'Never cash a check to buy equipment from a "vendor".',
        'Avoid paying through gift cards, UPI links, or cryptocurrency.',
      ],
    ),
    SafetyTip(
      id: 'protect_identity',
      category: 'Privacy',
      title: 'Protect sensitive personal data',
      summary:
          'Share banking details and government IDs only after signing a verified formal offer.',
      checklist: [
        'Never send OTPs, card numbers, or net-banking credentials.',
        'Watermark ID copies with the company name and date if needed.',
        'Beware of shortened URLs leading to look-alike application forms.',
      ],
    ),
    SafetyTip(
      id: 'watch_interview_flow',
      category: 'Process',
      title: 'Spot unusual interview flows',
      summary:
          'Genuine hiring includes structured conversations and reasonable decision timelines.',
      checklist: [
        'Be cautious of text-only interviews on Telegram or WhatsApp.',
        'Question instant offers made with no skill assessment.',
        'Treat extreme urgency ("reply in 1 hour") as a major red flag.',
      ],
    ),
  ];
}
