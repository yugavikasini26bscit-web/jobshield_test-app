import '../../../../core/utils/risk_score_helper.dart';
import '../../domain/entities/job_scan_result.dart';
import '../../domain/entities/red_flag.dart';
import '../../domain/repositories/scan_repository.dart';

class _HeuristicRule {
  const _HeuristicRule({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.weight,
    required this.keywords,
  });

  final String id;
  final String title;
  final String description;
  final RedFlagSeverity severity;
  final int weight;
  final List<String> keywords;
}

/// Offline heuristic engine that flags common fraudulent job-offer patterns.
class HeuristicScamAnalyzer {
  const HeuristicScamAnalyzer();

  static const List<_HeuristicRule> _rules = [
    _HeuristicRule(
      id: 'upfront_fee',
      title: 'Upfront payment or fee requested',
      description:
          'Legitimate employers never ask candidates to pay registration, training, or equipment fees.',
      severity: RedFlagSeverity.high,
      weight: 38,
      keywords: [
        'registration fee',
        'processing fee',
        'security deposit',
        'training fee',
        'pay first',
        'upfront payment',
        'refundable deposit',
        'wire transfer',
        'gift card',
        'upi payment',
        'crypto',
        'bitcoin',
      ],
    ),
    _HeuristicRule(
      id: 'fake_check_equipment',
      title: 'Check-cashing or equipment vendor scam',
      description:
          'Sending a check to deposit and purchase equipment from a specific vendor is a classic overpayment scam.',
      severity: RedFlagSeverity.high,
      weight: 36,
      keywords: [
        'cash this check',
        'deposit the check',
        'buy equipment from',
        'approved vendor',
        'mobile deposit',
        'home office check',
      ],
    ),
    _HeuristicRule(
      id: 'off_platform_chat',
      title: 'Off-platform messaging app interview',
      description:
          'Interviews conducted strictly over Telegram, WhatsApp, or Signal are a common phishing tactic.',
      severity: RedFlagSeverity.high,
      weight: 26,
      keywords: [
        'telegram',
        'whatsapp only',
        'contact on whatsapp',
        'signal app',
        'hangouts interview',
        'text-only interview',
      ],
    ),
    _HeuristicRule(
      id: 'task_scam',
      title: 'Suspicious task or recharge-based earning',
      description:
          'Offers asking you to like videos, rate apps, or recharge balances for commission are typically fraudulent task scams.',
      severity: RedFlagSeverity.high,
      weight: 30,
      keywords: [
        'rate apps',
        'like youtube videos',
        'subscribe and earn',
        'recharge balance',
        'commission per task',
        'prepaid task',
      ],
    ),
    _HeuristicRule(
      id: 'unrealistic_pay',
      title: 'Unrealistic pay for minimal effort',
      description:
          'Offers promising unusually high income for short hours or zero experience warrant careful verification.',
      severity: RedFlagSeverity.medium,
      weight: 22,
      keywords: [
        'earn \$500 a day',
        'earn \$1000',
        'easy money',
        'no experience required',
        'work 1 hour',
        'guaranteed income',
        'quick cash',
        'daily payout',
      ],
    ),
    _HeuristicRule(
      id: 'urgency_pressure',
      title: 'High-pressure urgency language',
      description:
          'Scammers rush candidates to act before they have time to research the company.',
      severity: RedFlagSeverity.medium,
      weight: 16,
      keywords: [
        'urgent hiring',
        'immediate joining today',
        'act now',
        'limited slots',
        'reply within 1 hour',
        'instant offer',
        'no interview',
      ],
    ),
    _HeuristicRule(
      id: 'sensitive_info',
      title: 'Premature request for sensitive data',
      description:
          'Requests for bank details, OTPs, or government ID numbers before a formal offer are dangerous.',
      severity: RedFlagSeverity.high,
      weight: 34,
      keywords: [
        'bank account details',
        'credit card',
        'cvv',
        'otp',
        'ssn',
        'social security',
        'aadhaar',
        'pan card photo',
        'passport scan',
      ],
    ),
  ];

  static const List<String> _freeEmailDomains = [
    'gmail.com',
    'yahoo.com',
    'hotmail.com',
    'outlook.com',
    'protonmail.com',
    'rediffmail.com',
  ];

  static const List<String> _shortenerDomains = [
    'bit.ly',
    'tinyurl.com',
    't.co',
    'goo.gl',
    'rb.gy',
    'shorturl.at',
  ];

  JobScanResult analyze(ScanRequest request) {
    final corpus = '${request.jobTitle} ${request.description}'.toLowerCase();
    final detectedFlags = <RedFlag>[];
    var score = 0;

    for (final rule in _rules) {
      String? matched;
      for (final keyword in rule.keywords) {
        if (corpus.contains(keyword)) {
          matched = keyword;
          break;
        }
      }
      if (matched != null) {
        detectedFlags.add(
          RedFlag(
            id: rule.id,
            title: rule.title,
            description: rule.description,
            severity: rule.severity,
            weight: rule.weight,
            matchedPhrase: matched,
          ),
        );
        score += rule.weight;
      }
    }

    final email = request.recruiterEmail?.toLowerCase() ?? '';
    if (email.contains('@')) {
      final domain = email.split('@').last.trim();
      if (_freeEmailDomains.contains(domain)) {
        final weight = request.strictMode ? 18 : 12;
        detectedFlags.add(
          RedFlag(
            id: 'free_email_domain',
            title: 'Personal email domain used',
            description:
                'Official corporate recruiters typically write from the company domain rather than @$domain.',
            severity: RedFlagSeverity.medium,
            weight: weight,
            matchedPhrase: '@$domain',
          ),
        );
        score += weight;
      }
    }

    final url = request.sourceUrl?.toLowerCase() ?? '';
    if (url.isNotEmpty) {
      if (url.startsWith('http://')) {
        detectedFlags.add(
          const RedFlag(
            id: 'insecure_url',
            title: 'Insecure application link (HTTP)',
            description:
                'The application link does not use HTTPS encryption to protect your submitted details.',
            severity: RedFlagSeverity.low,
            weight: 10,
            matchedPhrase: 'http://',
          ),
        );
        score += 10;
      }
      for (final shortener in _shortenerDomains) {
        if (url.contains(shortener)) {
          detectedFlags.add(
            RedFlag(
              id: 'shortened_url',
              title: 'Shortened or masked URL',
              description:
                  'Shortened links hide the true destination website. Verify the target domain carefully.',
              severity: RedFlagSeverity.medium,
              weight: 16,
              matchedPhrase: shortener,
            ),
          );
          score += 16;
          break;
        }
      }
    }

    if (request.strictMode && request.description.length < 80) {
      detectedFlags.add(
        const RedFlag(
          id: 'very_short_listing',
          title: 'Vague or very brief description',
          description:
              'Real job postings usually detail responsibilities, qualifications, and team context.',
          severity: RedFlagSeverity.low,
          weight: 10,
        ),
      );
      score += 10;
    }

    final clampedScore = score.clamp(0, 100);
    final level = RiskScoreHelper.levelFromScore(clampedScore);
    final now = DateTime.now();

    return JobScanResult(
      id: 'scan_${now.microsecondsSinceEpoch}',
      jobTitle: request.jobTitle,
      companyName: request.companyName,
      description: request.description,
      riskScore: clampedScore,
      riskLevel: level,
      redFlags: detectedFlags,
      scannedAt: now,
      recruiterEmail: request.recruiterEmail,
      sourceUrl: request.sourceUrl,
    );
  }
}
