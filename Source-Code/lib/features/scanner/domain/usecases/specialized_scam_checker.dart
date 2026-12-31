import '../../../../core/utils/risk_score_helper.dart';
import '../entities/job_scan_result.dart';
import '../entities/red_flag.dart';

/// Which specialized checker is being evaluated.
enum CheckerCategory { payment, recruiter, offer }

/// Suspicious payment methods frequently abused in job scams.
enum PaymentMethodType {
  none('None / Not asked'),
  bankOrUpi('Bank Transfer / UPI'),
  checkDeposit('Check Deposit'),
  giftCard('Gift Card'),
  crypto('Crypto / Bitcoin'),
  card('Credit / Debit Card');

  const PaymentMethodType(this.label);
  final String label;
}

/// Communication channel used by the recruiter.
enum RecruiterChannel {
  corporateEmail('Corporate Email'),
  linkedIn('LinkedIn / Portal'),
  personalEmail('Personal Email (Gmail/Yahoo)'),
  phoneSms('Phone / SMS'),
  messagingApp('WhatsApp / Telegram');

  const RecruiterChannel(this.label);
  final String label;
}

/// Structured warning signal explaining why a specific red flag was raised.
class CheckerFinding {
  const CheckerFinding({
    required this.id,
    required this.title,
    required this.severity,
    required this.weight,
    required this.explanation,
    required this.recommendation,
    this.matchedSignal,
  });

  final String id;
  final String title;
  final RedFlagSeverity severity;
  final int weight;
  final String explanation;
  final String recommendation;
  final String? matchedSignal;
}

/// Complete verdict returned by a specialized scam checker.
class SpecializedCheckResult {
  const SpecializedCheckResult({
    required this.category,
    required this.riskScore,
    required this.riskLevel,
    required this.warningHeadline,
    required this.summaryExplanation,
    required this.findings,
  });

  final CheckerCategory category;
  final int riskScore;
  final RiskLevel riskLevel;
  final String warningHeadline;
  final String summaryExplanation;
  final List<CheckerFinding> findings;

  int get highCount =>
      findings.where((f) => f.severity == RedFlagSeverity.high).length;
}

/// Input payload for checking suspicious payment requests.
class PaymentCheckInput {
  const PaymentCheckInput({
    this.messageText = '',
    this.paymentMethod = PaymentMethodType.none,
    this.amountRequested = '',
    this.hasUrgency = false,
  });

  final String messageText;
  final PaymentMethodType paymentMethod;
  final String amountRequested;
  final bool hasUrgency;
}

/// Input payload for verifying recruiter authenticity.
class RecruiterCheckInput {
  const RecruiterCheckInput({
    this.recruiterName = '',
    this.companyName = '',
    this.recruiterEmail = '',
    this.companyWebsite = '',
    this.channel = RecruiterChannel.corporateEmail,
  });

  final String recruiterName;
  final String companyName;
  final String recruiterEmail;
  final String companyWebsite;
  final RecruiterChannel channel;
}

/// Input payload for evaluating unrealistic job offers.
class OfferCheckInput {
  const OfferCheckInput({
    this.roleTitle = '',
    this.offeredSalary = '',
    this.hoursPerWeek = '',
    this.messageText = '',
    this.noInterview = false,
    this.guaranteedIncome = false,
  });

  final String roleTitle;
  final String offeredSalary;
  final String hoursPerWeek;
  final String messageText;
  final bool noInterview;
  final bool guaranteedIncome;
}

/// Offline heuristic analyzer powering JobShield's specialized checkers for
/// suspicious payments, fake recruiters, and unrealistic job offers.
class SpecializedScamChecker {
  const SpecializedScamChecker();

  static const List<String> _freeEmailDomains = [
    'gmail.com',
    'yahoo.com',
    'hotmail.com',
    'outlook.com',
    'protonmail.com',
    'rediffmail.com',
    'icloud.com',
    'live.com',
  ];

  static const List<String> _shortenerDomains = [
    'bit.ly',
    'tinyurl.com',
    't.co',
    'goo.gl',
    'rb.gy',
    'shorturl.at',
  ];

  /// Analyzes payment-related details for advance-fee and refund scams.
  SpecializedCheckResult checkPayment(PaymentCheckInput input) {
    final findings = <CheckerFinding>[];
    final lower = input.messageText.toLowerCase();
    var score = 0;

    switch (input.paymentMethod) {
      case PaymentMethodType.giftCard:
        findings.add(
          const CheckerFinding(
            id: 'pay_gift_card',
            title: 'Gift card payment requested',
            severity: RedFlagSeverity.high,
            weight: 45,
            matchedSignal: 'Gift Card',
            explanation:
                'Gift cards are untraceable and irreversible — no legitimate employer ever pays or collects hiring fees via gift cards.',
            recommendation:
                'Stop all communication immediately and never share gift card codes.',
          ),
        );
        score += 45;
      case PaymentMethodType.crypto:
        findings.add(
          const CheckerFinding(
            id: 'pay_crypto',
            title: 'Cryptocurrency transfer requested',
            severity: RedFlagSeverity.high,
            weight: 45,
            matchedSignal: 'Crypto / Bitcoin',
            explanation:
                'Crypto payments cannot be reversed once sent and are widely used in fake hiring and task-recharge scams.',
            recommendation:
                'Do not transfer Bitcoin, USDT, or any wallet balance to unlock a job.',
          ),
        );
        score += 45;
      case PaymentMethodType.checkDeposit:
        findings.add(
          const CheckerFinding(
            id: 'pay_check_deposit',
            title: 'Check-deposit equipment scam risk',
            severity: RedFlagSeverity.high,
            weight: 42,
            matchedSignal: 'Check Deposit',
            explanation:
                'Fake check scams send a fraudulent check and ask you to wire funds to a "vendor". Weeks later the check bounces and you owe the bank.',
            recommendation:
                'Never deposit a recruiter check to purchase laptops or supplies.',
          ),
        );
        score += 42;
      case PaymentMethodType.card:
        findings.add(
          const CheckerFinding(
            id: 'pay_card_details',
            title: 'Credit or debit card payment requested',
            severity: RedFlagSeverity.high,
            weight: 38,
            matchedSignal: 'Credit / Debit Card',
            explanation:
                'Sharing card numbers or CVVs for job onboarding puts you at immediate risk of unauthorized charges and identity theft.',
            recommendation:
                'Never enter card details to apply for or confirm a job offer.',
          ),
        );
        score += 38;
      case PaymentMethodType.bankOrUpi:
        findings.add(
          const CheckerFinding(
            id: 'pay_bank_upi',
            title: 'Direct bank transfer or UPI ask',
            severity: RedFlagSeverity.high,
            weight: 35,
            matchedSignal: 'Bank Transfer / UPI',
            explanation:
                'Real companies cover onboarding, verification, and laptop expenses themselves rather than collecting bank or UPI transfers from candidates.',
            recommendation:
                'Refuse to send any deposit or fee before or during recruitment.',
          ),
        );
        score += 35;
      case PaymentMethodType.none:
        break;
    }

    final parsedAmount = _extractNumber(input.amountRequested);
    if (parsedAmount != null && parsedAmount > 0) {
      final isLarge = parsedAmount >= 500;
      final weight = isLarge ? 30 : 20;
      findings.add(
        CheckerFinding(
          id: 'pay_nonzero_amount',
          title: 'Upfront amount requested',
          severity: isLarge ? RedFlagSeverity.high : RedFlagSeverity.medium,
          weight: weight,
          matchedSignal: input.amountRequested.trim(),
          explanation:
              'Even a small "refundable" deposit is a classic advance-fee trap; scammers often follow up with larger fee demands.',
          recommendation:
              'Treat any upfront monetary requirement as a strong scam warning.',
        ),
      );
      score += weight;
    }

    const feeKeywords = [
      'registration fee',
      'security deposit',
      'processing fee',
      'training fee',
      'refundable deposit',
      'equipment fee',
      'recharge balance',
      'verification fee',
      'bond amount',
      'pay first',
    ];
    final matchedFee = _firstNonNegatedMatch(lower, feeKeywords);
    if (matchedFee != null) {
      findings.add(
        CheckerFinding(
          id: 'pay_fee_keyword',
          title: 'Advance fee phrasing detected',
          severity: RedFlagSeverity.high,
          weight: 32,
          matchedSignal: matchedFee,
          explanation:
              'Messages mentioning "$matchedFee" attempt to normalize paying to get hired, which legitimate employers prohibit.',
          recommendation:
              'Verify directly on the company’s official careers page — never pay via chat.',
        ),
      );
      score += 32;
    }

    if (input.hasUrgency ||
        _firstMatch(lower, const [
              'pay today',
              'within 1 hour',
              'immediately',
              'urgent payment',
              'last chance',
            ]) !=
            null) {
      findings.add(
        const CheckerFinding(
          id: 'pay_urgency',
          title: 'Urgent payment pressure',
          severity: RedFlagSeverity.medium,
          weight: 18,
          matchedSignal: 'Time pressure',
          explanation:
              'Scammers create fake deadlines so you pay before consulting friends, banks, or official HR contacts.',
          recommendation:
              'Pause for at least 24 hours and report rushed payment requests.',
        ),
      );
      score += 18;
    }

    return _buildResult(
      category: CheckerCategory.payment,
      rawScore: score,
      findings: findings,
    );
  }

  /// Analyzes recruiter identity, email domain, website, and contact channel.
  SpecializedCheckResult checkRecruiter(RecruiterCheckInput input) {
    final findings = <CheckerFinding>[];
    var score = 0;

    final email = input.recruiterEmail.trim().toLowerCase();
    final company = input.companyName.trim().toLowerCase();
    final website = input.companyWebsite.trim().toLowerCase();
    final name = input.recruiterName.trim().toLowerCase();

    if (input.channel == RecruiterChannel.messagingApp) {
      findings.add(
        const CheckerFinding(
          id: 'rec_messaging_app',
          title: 'Recruiter uses WhatsApp or Telegram',
          severity: RedFlagSeverity.high,
          weight: 34,
          matchedSignal: 'WhatsApp / Telegram',
          explanation:
              'Impersonators hide on encrypted chat apps to bypass corporate email logs and job-platform safety monitoring.',
          recommendation:
              'Ask to continue strictly through a verified corporate email address.',
        ),
      );
      score += 34;
    } else if (input.channel == RecruiterChannel.personalEmail) {
      findings.add(
        const CheckerFinding(
          id: 'rec_personal_channel',
          title: 'Unverified personal email channel',
          severity: RedFlagSeverity.medium,
          weight: 18,
          matchedSignal: 'Personal Email',
          explanation:
              'Established organizations rarely conduct official hiring through free consumer email accounts.',
          recommendation:
              'Look up the recruiter on LinkedIn and verify with the company directly.',
        ),
      );
      score += 18;
    }

    String? emailDomain;
    if (email.contains('@')) {
      emailDomain = email.split('@').last.trim();
      if (_freeEmailDomains.contains(emailDomain)) {
        findings.add(
          CheckerFinding(
            id: 'rec_free_domain',
            title: 'Free personal email domain',
            severity: RedFlagSeverity.medium,
            weight: 22,
            matchedSignal: '@$emailDomain',
            explanation:
                'Anyone can create a free @$emailDomain account claiming to represent a well-known employer.',
            recommendation:
                'Confirm the recruiter’s identity via the company’s official website domain.',
          ),
        );
        score += 22;
      } else if (company.isNotEmpty) {
        final companyToken = _primaryToken(company);
        if (companyToken.length >= 3 && !emailDomain.contains(companyToken)) {
          findings.add(
            CheckerFinding(
              id: 'rec_domain_mismatch',
              title: 'Email domain does not match company',
              severity: RedFlagSeverity.high,
              weight: 30,
              matchedSignal: '@$emailDomain vs $company',
              explanation:
                  'The recruiter email domain (@$emailDomain) does not appear to match "${input.companyName.trim()}". This is common in spoofing and look-alike scams.',
              recommendation:
                  'Check the exact spelling of the corporate domain and verify with HR.',
            ),
          );
          score += 30;
        }
      }
    }

    if (website.isNotEmpty) {
      if (website.startsWith('http://')) {
        findings.add(
          const CheckerFinding(
            id: 'rec_http_site',
            title: 'Insecure website link (HTTP)',
            severity: RedFlagSeverity.low,
            weight: 12,
            matchedSignal: 'http://',
            explanation:
                'Modern corporate career portals use HTTPS encryption to protect applicant data.',
            recommendation:
                'Avoid typing personal or login details into non-HTTPS pages.',
          ),
        );
        score += 12;
      }
      final shortener = _firstMatch(website, _shortenerDomains);
      if (shortener != null) {
        findings.add(
          CheckerFinding(
            id: 'rec_short_url',
            title: 'Masked or shortened company link',
            severity: RedFlagSeverity.medium,
            weight: 20,
            matchedSignal: shortener,
            explanation:
                'Shortened URLs ($shortener) disguise the true destination and often lead to phishing forms.',
            recommendation:
                'Search the company name independently and navigate directly to its site.',
          ),
        );
        score += 20;
      }

      if (emailDomain != null &&
          !_freeEmailDomains.contains(emailDomain) &&
          !website.contains(emailDomain)) {
        findings.add(
          CheckerFinding(
            id: 'rec_site_email_mismatch',
            title: 'Email and website domains disagree',
            severity: RedFlagSeverity.medium,
            weight: 20,
            matchedSignal: emailDomain,
            explanation:
                'The recruiter’s email domain does not match the provided company website.',
            recommendation:
                'Confirm whether this agency is an authorized hiring partner before responding.',
          ),
        );
        score += 20;
      }
    } else if (input.recruiterEmail.trim().isNotEmpty ||
        input.companyName.trim().isNotEmpty) {
      findings.add(
        const CheckerFinding(
          id: 'rec_missing_site',
          title: 'No official company website provided',
          severity: RedFlagSeverity.low,
          weight: 10,
          matchedSignal: 'Missing URL',
          explanation:
              'Lack of a verifiable website makes it harder to confirm the employer’s legitimacy.',
          recommendation:
              'Independently search for an official website and registered business profile.',
        ),
      );
      score += 10;
    }

    if (name.isNotEmpty &&
        RegExp(r'^(hr|hiring|admin|recruit)\b.*\d{2,}$').hasMatch(name)) {
      findings.add(
        CheckerFinding(
          id: 'rec_generic_name',
          title: 'Generic or numbered recruiter alias',
          severity: RedFlagSeverity.medium,
          weight: 16,
          matchedSignal: input.recruiterName.trim(),
          explanation:
              'Throwaway scam accounts often use generic labels like "HR Dept 2026" instead of a real recruiter’s full name.',
          recommendation:
              'Request the recruiter’s full name and verify their profile on LinkedIn.',
        ),
      );
      score += 16;
    }

    return _buildResult(
      category: CheckerCategory.recruiter,
      rawScore: score,
      findings: findings,
    );
  }

  /// Analyzes salary claims, work hours, interview skips, and hype phrases.
  SpecializedCheckResult checkOffer(OfferCheckInput input) {
    final findings = <CheckerFinding>[];
    final lower = '${input.roleTitle} ${input.offeredSalary} ${input.messageText}'
        .toLowerCase();
    var score = 0;

    if (input.noInterview) {
      findings.add(
        const CheckerFinding(
          id: 'offer_no_interview',
          title: 'Instant job offer with no interview',
          severity: RedFlagSeverity.high,
          weight: 34,
          matchedSignal: 'No interview required',
          explanation:
              'Legitimate employers evaluate skills and fit through at least one structured interview before extending an offer.',
          recommendation:
              'Be highly skeptical of instant hiring letters sent before speaking to a team.',
        ),
      );
      score += 34;
    }

    if (input.guaranteedIncome) {
      findings.add(
        const CheckerFinding(
          id: 'offer_guaranteed_income',
          title: 'Guaranteed easy income promised',
          severity: RedFlagSeverity.medium,
          weight: 24,
          matchedSignal: 'Guaranteed income',
          explanation:
              'Promises of fixed, effortless earnings regardless of output are heavily associated with pyramid and task scams.',
          recommendation:
              'Ask for a standard written contract outlining clear deliverables and payroll terms.',
        ),
      );
      score += 24;
    }

    final hours = _extractNumber(input.hoursPerWeek);
    final salaryLower = input.offeredSalary.toLowerCase();
    final salaryAmount = _extractNumber(input.offeredSalary);

    final looksDailyHigh = (salaryLower.contains('day') ||
            salaryLower.contains('daily')) &&
        salaryAmount != null &&
        salaryAmount >= 250;
    final looksMonthlyHigh = salaryLower.contains('month') &&
        salaryAmount != null &&
        salaryAmount >= 12000 &&
        !salaryLower.contains('inr') &&
        !salaryLower.contains('₹');
    final looksHourlyHigh = (salaryLower.contains('hour') ||
            salaryLower.contains('/hr')) &&
        salaryAmount != null &&
        salaryAmount >= 120;

    if (looksDailyHigh || looksMonthlyHigh || looksHourlyHigh) {
      findings.add(
        CheckerFinding(
          id: 'offer_excessive_pay',
          title: 'Unusually high compensation claim',
          severity: RedFlagSeverity.high,
          weight: 30,
          matchedSignal: input.offeredSalary.trim(),
          explanation:
              'Pay claims significantly above normal market rates are designed to bypass caution and hook applicants quickly.',
          recommendation:
              'Benchmark this salary against trusted job boards for the same role and location.',
        ),
      );
      score += 30;
    }

    if (hours != null && hours > 0 && hours <= 10) {
      findings.add(
        CheckerFinding(
          id: 'offer_minimal_hours',
          title: 'Minimal work hours promised',
          severity: RedFlagSeverity.medium,
          weight: 18,
          matchedSignal: '${input.hoursPerWeek.trim()} hrs/wk',
          explanation:
              'High-paying roles advertising only a few effortless hours per week frequently turn out to be advance-fee or money-mule scams.',
          recommendation:
              'Request a clear day-to-day schedule and verify how performance is measured.',
        ),
      );
      score += 18;
    }

    const hypeKeywords = [
      'easy money',
      'no experience required',
      'quick cash',
      'daily payout',
      'passive income',
      'work 1 hour',
      'earn \$500 a day',
      'earn \$1000',
      'double your money',
    ];
    final matchedHype = _firstMatch(lower, hypeKeywords);
    if (matchedHype != null) {
      findings.add(
        CheckerFinding(
          id: 'offer_hype_language',
          title: 'Too-good-to-be-true phrasing',
          severity: RedFlagSeverity.medium,
          weight: 22,
          matchedSignal: matchedHype,
          explanation:
              'Phrases like "$matchedHype" appeal to urgency and profit rather than describing authentic job responsibilities.',
          recommendation:
              'Ask for concrete role requirements, team structure, and reporting manager details.',
        ),
      );
      score += 22;
    }

    return _buildResult(
      category: CheckerCategory.offer,
      rawScore: score,
      findings: findings,
    );
  }

  SpecializedCheckResult _buildResult({
    required CheckerCategory category,
    required int rawScore,
    required List<CheckerFinding> findings,
  }) {
    final clamped = rawScore.clamp(0, 100);
    final level = RiskScoreHelper.levelFromScore(clamped);

    final topic = switch (category) {
      CheckerCategory.payment => 'payment request',
      CheckerCategory.recruiter => 'recruiter profile',
      CheckerCategory.offer => 'job offer',
    };

    final headline = switch (level) {
      RiskLevel.low => 'Low Warning Level — $topic looks reasonable',
      RiskLevel.medium => 'Caution Warning — verify this $topic closely',
      RiskLevel.high => 'High Warning Level — likely fraudulent $topic',
    };

    final summary = findings.isEmpty
        ? 'No suspicious patterns were found in the details entered. Still follow standard employer verification before sharing sensitive documents.'
        : 'JobShield identified ${findings.length} red flag${findings.length == 1 ? '' : 's'} scoring $clamped/100. Review each explanation and safety recommendation below before proceeding.';

    return SpecializedCheckResult(
      category: category,
      riskScore: clamped,
      riskLevel: level,
      warningHeadline: headline,
      summaryExplanation: summary,
      findings: findings,
    );
  }

  String? _firstMatch(String text, List<String> keywords) {
    for (final keyword in keywords) {
      if (text.contains(keyword)) return keyword;
    }
    return null;
  }

  /// Avoids false positives when a fee phrase is clearly negated (e.g. "no registration fee").
  String? _firstNonNegatedMatch(String text, List<String> keywords) {
    for (final keyword in keywords) {
      var startIndex = 0;
      while (true) {
        final index = text.indexOf(keyword, startIndex);
        if (index == -1) break;
        final prefixStart = index - 28 < 0 ? 0 : index - 28;
        final prefix = text.substring(prefixStart, index);
        final isNegated = RegExp(
          r'\b(no|zero|never|without|not\s+any)\b[^.!?;]*$',
        ).hasMatch(prefix);
        if (!isNegated) return keyword;
        startIndex = index + keyword.length;
      }
    }
    return null;
  }

  double? _extractNumber(String raw) {
    final cleaned = raw.replaceAll(',', '');
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(cleaned);
    if (match == null) return null;
    return double.tryParse(match.group(1)!);
  }

  String _primaryToken(String companyName) {
    final cleaned = companyName
        .replaceAll(RegExp(r'\b(llc|inc|ltd|corp|pvt|limited|technologies|labs|group)\b'), '')
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.isEmpty ? '' : parts.first;
  }
}
