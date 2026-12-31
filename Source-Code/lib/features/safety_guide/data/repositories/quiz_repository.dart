import '../../domain/entities/quiz_question.dart';

/// Offline question bank for JobShield's multi-level scam-awareness quiz.
class QuizRepository {
  const QuizRepository();

  List<QuizQuestion> getAllQuestions() => const [
    // EASY — 5 questions
    QuizQuestion(
      id: 'easy_1',
      difficulty: QuizDifficulty.easy,
      category: 'Payments',
      prompt:
          'A recruiter asks for a ₹1,500 "refundable registration fee" before your interview. What should you do?',
      options: [
        'Pay it quickly to reserve your interview slot',
        'Decline and stop replying immediately',
        'Offer to pay half now and half after joining',
        'Send the fee via gift card for safety',
      ],
      correctIndex: 1,
      explanation:
          'Legitimate employers cover all hiring and onboarding costs. Any upfront fee—even labeled "refundable"—is a classic advance-fee scam.',
    ),
    QuizQuestion(
      id: 'easy_2',
      difficulty: QuizDifficulty.easy,
      category: 'Verification',
      prompt:
          'Which email address is most likely to belong to an official corporate recruiter at Acme Labs?',
      options: [
        'acmelabs.hr2026@gmail.com',
        'fast.jobs.acmelabs@yahoo.com',
        'careers@acmelabs.com',
        'hiring.manager99@outlook.com',
      ],
      correctIndex: 2,
      explanation:
          'Official recruiters communicate from the company’s own corporate domain rather than free personal email services like Gmail or Yahoo.',
    ),
    QuizQuestion(
      id: 'easy_3',
      difficulty: QuizDifficulty.easy,
      category: 'Privacy',
      prompt:
          'When is it safe to share sensitive banking details or government ID scans with an employer?',
      options: [
        'Inside the first WhatsApp message',
        'Before attending any interview',
        'Only after signing a verified formal offer',
        'Whenever a recruiter promises instant hiring',
      ],
      correctIndex: 2,
      explanation:
          'Before a verified contract is signed, recruiters only need your resume or portfolio—never bank details, OTPs, or ID scans.',
    ),
    QuizQuestion(
      id: 'easy_4',
      difficulty: QuizDifficulty.easy,
      category: 'Reporting',
      prompt:
          'In India, which toll-free helpline should you call immediately if you lose money to a job scam?',
      options: ['1000', '1930', '1800-JOB', '1144'],
      correctIndex: 1,
      explanation:
          '1930 is India’s 24×7 National Cyber Crime Helpline. Calling rapidly helps authorities attempt to freeze fraudulent transfers.',
    ),
    QuizQuestion(
      id: 'easy_5',
      difficulty: QuizDifficulty.easy,
      category: 'Process',
      prompt:
          'Which message sounds most like an unrealistic "too-good-to-be-true" scam offer?',
      options: [
        'Earn \$500/day working 1 hour with no experience required!',
        '40 hrs/week junior developer role with 2 technical interviews',
        'Paid summer internship listed on the company careers portal',
        'Full-time analyst role requiring SQL and portfolio review',
      ],
      correctIndex: 0,
      explanation:
          'Promises of extraordinarily high daily payouts for minimal hours and zero experience are designed to hook applicants into task or fee scams.',
    ),

    // MEDIUM — 5 questions
    QuizQuestion(
      id: 'med_1',
      difficulty: QuizDifficulty.medium,
      category: 'Process',
      prompt:
          'A recruiter insists on conducting your entire job interview via Telegram text chat and sends an instant offer in 10 minutes. What is the biggest red flag?',
      options: [
        'Using digital tools for interviews',
        'Off-platform text-only chat combined with no real assessment',
        'Hiring remotely across cities',
        'Sending follow-up messages quickly',
      ],
      correctIndex: 1,
      explanation:
          'Impersonators rely on encrypted messaging apps like Telegram or WhatsApp to hide from corporate email logs and skip genuine interviews.',
    ),
    QuizQuestion(
      id: 'med_2',
      difficulty: QuizDifficulty.medium,
      category: 'Verification',
      prompt:
          'You receive a job link starting with "http://bit.ly/instant-job". What is the safest next step?',
      options: [
        'Click the link and log in with your email password',
        'Forward it to friends so they can check it for you',
        'Open the company’s official careers website manually instead',
        'Reply asking for a different shortened link',
      ],
      correctIndex: 2,
      explanation:
          'Shortened URLs hide the real destination and non-HTTPS (http://) links lack encryption. Always navigate directly to the official careers portal.',
    ),
    QuizQuestion(
      id: 'med_3',
      difficulty: QuizDifficulty.medium,
      category: 'Payments',
      prompt:
          'Why do scammers frequently request payment via gift cards or cryptocurrency?',
      options: [
        'Because companies get tax discounts on gift cards',
        'Because those payments are fast and nearly impossible to reverse',
        'Because banks prohibit normal salary transfers',
        'Because they verify the candidate’s identity automatically',
      ],
      correctIndex: 1,
      explanation:
          'Gift cards and crypto transfers are untraceable and irreversible, making it extremely hard for victims to recover stolen money.',
    ),
    QuizQuestion(
      id: 'med_4',
      difficulty: QuizDifficulty.medium,
      category: 'Process',
      prompt:
          'A message says: "URGENT! Reply within 1 hour with your deposit or we give your slot away." What tactic is being used?',
      options: [
        'Standard HR scheduling etiquette',
        'Artificial urgency pressure to prevent research',
        'Background check verification',
        'Automated calendar synchronization',
      ],
      correctIndex: 1,
      explanation:
          'High-pressure deadlines are meant to stop candidates from checking company reviews, asking mentors, or spotting warning signs.',
    ),
    QuizQuestion(
      id: 'med_5',
      difficulty: QuizDifficulty.medium,
      category: 'Privacy',
      prompt:
          'What smart precaution reduces fraud risk if a verified employer legitimately asks for a scanned ID after hiring?',
      options: [
        'Post the ID scan on LinkedIn for transparency',
        'Send your banking OTP alongside the ID',
        'Add a subtle watermark noting the company name and date',
        'Email it to multiple personal Gmail accounts',
      ],
      correctIndex: 2,
      explanation:
          'Watermarking an ID copy ("For XYZ Ltd. verification only — date") makes it far harder for anyone to reuse your ID for unrelated fraud.',
    ),

    // HARD — 5 questions
    QuizQuestion(
      id: 'hard_1',
      difficulty: QuizDifficulty.hard,
      category: 'Payments',
      prompt:
          'A remote employer mails a check to your bank app to "buy a laptop from our approved vendor". Days later the funds appear. What happens if you pay the vendor?',
      options: [
        'Nothing—once funds appear in the app, the check is guaranteed',
        'The vendor refunds extra money automatically',
        'The check can still bounce weeks later, leaving you owing the full loss',
        'The bank always reimburses wire transfers made to vendors',
      ],
      correctIndex: 2,
      explanation:
          'Banks temporarily make check funds visible before final clearing. When the forged check bounces, the bank deducts the entire amount from your account.',
    ),
    QuizQuestion(
      id: 'hard_2',
      difficulty: QuizDifficulty.hard,
      category: 'Verification',
      prompt:
          'Which email domain represents a subtle look-alike (typosquatting) spoofing attempt for "Infosys"?',
      options: [
        'careers@infosys.com',
        'hr@lnfosys-careers.com (lowercase L replacing I)',
        'recruiting@infosys.com',
        'talent@infosys.com',
      ],
      correctIndex: 1,
      explanation:
          'Typosquatting swaps visually similar characters—like lowercase "l" for "i" or "rn" for "m"—to trick candidates into trusting fake domains.',
    ),
    QuizQuestion(
      id: 'hard_3',
      difficulty: QuizDifficulty.hard,
      category: 'Legal (India)',
      prompt:
          'Under India’s Information Technology Act, 2000, which section covers online cheating by personation using a computer or phone?',
      options: ['Section 43A', 'Section 66D', 'Section 12A', 'Section 79B'],
      correctIndex: 1,
      explanation:
          'Section 66D of the IT Act, 2000 penalizes cheating by personation using a computer resource—such as spoofed recruiter emails or fake portals.',
    ),
    QuizQuestion(
      id: 'hard_4',
      difficulty: QuizDifficulty.hard,
      category: 'Legal (India)',
      prompt:
          'Under the Bharatiya Nyaya Sanhita (BNS), 2023, which section replaces IPC 420 for cheating and dishonest inducement to pay money?',
      options: ['Section 103', 'Section 223', 'Section 318', 'Section 351'],
      correctIndex: 2,
      explanation:
          'Section 318 of BNS, 2023 covers cheating and dishonestly inducing someone to deliver money or property (formerly IPC Sections 415/420).',
    ),
    QuizQuestion(
      id: 'hard_5',
      difficulty: QuizDifficulty.hard,
      category: 'Reporting',
      prompt:
          'After discovering a fake job offer where you accidentally paid via UPI, which sequence of actions is strongest?',
      options: [
        'Delete the chat so scammers cannot see it, then wait a week',
        'Preserve screenshots & UTR ID, call 1930, alert your bank, and file at cybercrime.gov.in',
        'Send a second payment hoping they refund the first one',
        'Only comment on social media without reporting officially',
      ],
      correctIndex: 1,
      explanation:
          'Preserving unedited screenshots and payment UTR references lets authorities trace funds quickly via 1930 and your formal cybercrime.gov.in complaint.',
    ),
  ];

  List<QuizQuestion> getByDifficulty(QuizDifficulty difficulty) =>
      getAllQuestions().where((q) => q.difficulty == difficulty).toList();
}
