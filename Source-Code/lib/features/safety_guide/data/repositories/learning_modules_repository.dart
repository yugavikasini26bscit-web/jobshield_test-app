import '../../domain/entities/learning_module.dart';

/// Curated offline repository supplying categorized JobShield learning modules
/// and structured lessons. Module IDs align with SafetyGuideRepository so
/// completion progress stays synchronized with the Dashboard.
class LearningModulesRepository {
  const LearningModulesRepository();

  List<LearningModule> getModules() => const [
    LearningModule(
      id: 'verify_employer',
      category: 'Verification',
      title: 'Verify Employers & Recruiters',
      description:
          'Learn how to spot spoofed domains, verify company legitimacy, and confirm real HR identities before replying.',
      difficulty: 'Beginner',
      lessons: [
        LearningLesson(
          id: 'verify_email_domains',
          order: 1,
          title: 'Inspect recruiter email domains',
          durationMinutes: 2,
          summary:
              'Corporate recruiters write from the organization’s official domain. Look closely for free accounts or subtle spelling swaps like "@acrne-jobs.xyz".',
          redFlagExample:
              'hr.careers2026@gmail.com claiming to hire directly for a global tech firm.',
          safePractice:
              'Compare the sender domain character-by-character with the company’s official website.',
        ),
        LearningLesson(
          id: 'verify_official_portal',
          order: 2,
          title: 'Cross-check on the careers portal',
          durationMinutes: 2,
          summary:
              'Legitimate open roles almost always appear on the company’s official careers page with matching job title, location, and responsibilities.',
          redFlagExample:
              'A recruiter pushes a shortened bit.ly link saying "apply here immediately, not listed publicly".',
          safePractice:
              'Open a new browser tab, search the company name, and verify the exact posting directly.',
        ),
        LearningLesson(
          id: 'verify_company_reviews',
          order: 3,
          title: 'Research reputation & LinkedIn history',
          durationMinutes: 3,
          summary:
              'Established companies have verifiable employee profiles, consistent posting history, and realistic applicant reviews online.',
          redFlagExample:
              'Zero employees listed on LinkedIn and dozens of warnings when searching "<company> scam".',
          safePractice:
              'Search the company name alongside "scam", "fraud", or "fake offer" before sharing documents.',
        ),
      ],
    ),
    LearningModule(
      id: 'never_pay_fees',
      category: 'Payments',
      title: 'Spot Advance-Fee & Check Scams',
      description:
          'Understand why real employers never charge candidates and recognize gift card, crypto, and fake equipment-check traps.',
      difficulty: 'Beginner',
      lessons: [
        LearningLesson(
          id: 'pay_no_registration_fee',
          order: 1,
          title: 'Why real jobs never charge fees',
          durationMinutes: 2,
          summary:
              'Companies pay for recruiting, background checks, laptops, and training. Requests for "refundable" deposits are classic advance-fee fraud.',
          redFlagExample:
              '"Pay ₹1,500 refundable security deposit to confirm your onboarding slot today."',
          safePractice:
              'Politely stop replying immediately whenever any upfront payment is requested.',
        ),
        LearningLesson(
          id: 'pay_risky_methods',
          order: 2,
          title: 'Recognize untraceable payment asks',
          durationMinutes: 2,
          summary:
              'Scammers favor gift cards, cryptocurrency, and instant UPI transfers because victims cannot easily reverse them once sent.',
          redFlagExample:
              'Being told to buy gift cards or recharge a prepaid task wallet to unlock earnings.',
          safePractice:
              'Never transfer funds via gift cards, crypto wallets, or unknown UPI handles for work.',
        ),
        LearningLesson(
          id: 'pay_fake_check_trap',
          order: 3,
          title: 'Avoid fake equipment-check scams',
          durationMinutes: 3,
          summary:
              'A scammer sends a fake check for "home office gear" and asks you to send part of it to their vendor. Weeks later the check bounces.',
          redFlagExample:
              '"Deposit this check on mobile banking and wire the remaining balance to our approved supplier."',
          safePractice:
              'Remember: banks display funds temporarily before final clearance. Never wire money back.',
        ),
      ],
    ),
    LearningModule(
      id: 'protect_identity',
      category: 'Privacy',
      title: 'Protect Your Identity & Data',
      description:
          'Safeguard OTPs, bank accounts, government IDs, and personal credentials during every step of your job search.',
      difficulty: 'Intermediate',
      lessons: [
        LearningLesson(
          id: 'privacy_never_share_early',
          order: 1,
          title: 'Delay sensitive documents until hired',
          durationMinutes: 2,
          summary:
              'Payroll details, PAN/Aadhaar, SSN, or passport scans belong strictly in formal onboarding — never in an initial chat or application form.',
          redFlagExample:
              '"Send a clear photo of your ID card and bank passbook before your interview."',
          safePractice:
              'Share only your resume and portfolio until a verified written offer is signed.',
        ),
        LearningLesson(
          id: 'privacy_watermark_copies',
          order: 2,
          title: 'Watermark ID copies when required',
          durationMinutes: 2,
          summary:
              'If a legitimate employer requests verification documents after hiring, adding a subtle diagonal watermark prevents reuse in fraud.',
          redFlagExample:
              'Sending plain unwatermarked ID scans over WhatsApp where they can be forwarded.',
          safePractice:
              'Add text like "For XYZ Ltd. verification only — DD/MM/YYYY" across non-critical margins.',
        ),
        LearningLesson(
          id: 'privacy_phishing_links',
          order: 3,
          title: 'Spot insecure & look-alike forms',
          durationMinutes: 2,
          summary:
              'Fake onboarding links use HTTP (unencrypted) or mimic login pages to steal email passwords, OTPs, and banking credentials.',
          redFlagExample:
              'An http:// link asking you to sign in with your bank or personal Google password.',
          safePractice:
              'Verify HTTPS, inspect the exact root domain, and never share OTPs with recruiters.',
        ),
      ],
    ),
    LearningModule(
      id: 'watch_interview_flow',
      category: 'Process',
      title: 'Recognize Fake Interview Flows',
      description:
          'Identify off-platform chat interviews, high-pressure deadlines, and too-good-to-be-true compensation claims.',
      difficulty: 'Intermediate',
      lessons: [
        LearningLesson(
          id: 'process_chat_only',
          order: 1,
          title: 'Spot Telegram & WhatsApp-only hiring',
          durationMinutes: 2,
          summary:
              'Authentic hiring involves structured email threads and live voice or video calls — not strictly anonymous text chats on messaging apps.',
          redFlagExample:
              '"Your interview will happen only via Telegram text chat in 10 minutes."',
          safePractice:
              'Ask for a formal video call invite sent from a verified corporate email address.',
        ),
        LearningLesson(
          id: 'process_urgency_pressure',
          order: 2,
          title: 'Defuse artificial urgency tactics',
          durationMinutes: 2,
          summary:
              'Scammers pressure candidates to "accept within 1 hour" so you don’t have time to ask mentors, research reviews, or spot warning signs.',
          redFlagExample:
              '"Instant offer! Reply NOW or we give your slot away to someone else immediately."',
          safePractice:
              'Real employers allow reasonable decision time — always take time to verify calmly.',
        ),
        LearningLesson(
          id: 'process_unrealistic_pay',
          order: 3,
          title: 'Evaluate unrealistic pay & task offers',
          durationMinutes: 3,
          summary:
              'Promises of huge daily payouts for minimal hours or liking videos/rating apps are classic signals of task or money-mule scams.',
          redFlagExample:
              '"Earn \$500/day working 1 hour from home with zero experience required!"',
          safePractice:
              'Compare offered pay with realistic market ranges for the exact role and seniority.',
        ),
      ],
    ),
  ];

  LearningModule? findById(String id) {
    for (final module in getModules()) {
      if (module.id == id) return module;
    }
    return null;
  }

  int get totalLessons =>
      getModules().fold<int>(0, (sum, module) => sum + module.lessons.length);
}
