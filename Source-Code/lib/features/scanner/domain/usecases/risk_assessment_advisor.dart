import '../../domain/entities/job_scan_result.dart';
import '../../domain/entities/red_flag.dart';

/// Represents a categorized contribution to an offer's total risk score.
class RiskCategoryBreakdown {
  const RiskCategoryBreakdown({
    required this.category,
    required this.points,
    required this.flagCount,
  });

  final String category;
  final int points;
  final int flagCount;
}

/// Actionable safety step tailored to the detected risk signals.
class SafetyRecommendationItem {
  const SafetyRecommendationItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.isCritical,
  });

  final String id;
  final String title;
  final String detail;
  final bool isCritical;
}

/// Complete human-readable risk verdict, explanation, breakdown, and action plan.
class RiskAssessmentReport {
  const RiskAssessmentReport({
    required this.level,
    required this.riskTierRange,
    required this.warningHeadline,
    required this.explanation,
    required this.highSeverityCount,
    required this.mediumSeverityCount,
    required this.lowSeverityCount,
    required this.categoryBreakdown,
    required this.recommendations,
    required this.doNotShareItems,
  });

  final RiskLevel level;
  final String riskTierRange;
  final String warningHeadline;
  final String explanation;
  final int highSeverityCount;
  final int mediumSeverityCount;
  final int lowSeverityCount;
  final List<RiskCategoryBreakdown> categoryBreakdown;
  final List<SafetyRecommendationItem> recommendations;
  final List<String> doNotShareItems;
}

/// Generates clear explanations, category breakdowns, and safety recommendations
/// for any analyzed [JobScanResult].
abstract final class RiskAssessmentAdvisor {
  static RiskAssessmentReport build(JobScanResult result) {
    final flags = result.redFlags;
    final highCount = flags
        .where((f) => f.severity == RedFlagSeverity.high)
        .length;
    final mediumCount = flags
        .where((f) => f.severity == RedFlagSeverity.medium)
        .length;
    final lowCount = flags
        .where((f) => f.severity == RedFlagSeverity.low)
        .length;
    final ids = flags.map((f) => f.id).toSet();

    final tierRange = switch (result.riskLevel) {
      RiskLevel.low => '0–29',
      RiskLevel.medium => '30–59',
      RiskLevel.high => '60–100',
    };

    final headline = switch (result.riskLevel) {
      RiskLevel.low => 'Low Risk — Standard Verification Recommended',
      RiskLevel.medium => 'Caution — Verify Recruiter Before Responding',
      RiskLevel.high => 'High Scam Risk — Pause & Do Not Send Money or Data',
    };

    final explanation = _buildExplanation(
      result: result,
      highCount: highCount,
      mediumCount: mediumCount,
      lowCount: lowCount,
    );

    final breakdown = _buildCategoryBreakdown(flags);
    final recommendations = _buildRecommendations(result.riskLevel, ids);
    final doNotShare = _buildDoNotShare(result.riskLevel, ids);

    return RiskAssessmentReport(
      level: result.riskLevel,
      riskTierRange: tierRange,
      warningHeadline: headline,
      explanation: explanation,
      highSeverityCount: highCount,
      mediumSeverityCount: mediumCount,
      lowSeverityCount: lowCount,
      categoryBreakdown: breakdown,
      recommendations: recommendations,
      doNotShareItems: doNotShare,
    );
  }

  static String tipForFlag(RedFlag flag) => switch (flag.id) {
    'upfront_fee' => 'Stop immediately if any payment or deposit is requested.',
    'fake_check_equipment' => 'Never deposit a recruiter check to buy equipment.',
    'off_platform_chat' =>
      'Insist on an official email thread and video call interview.',
    'task_scam' =>
      'Avoid "recharge" or pay-to-unlock task platforms entirely.',
    'unrealistic_pay' =>
      'Compare the salary against market rates for the same role.',
    'urgency_pressure' =>
      'Take at least 24 hours to verify the company independently.',
    'sensitive_info' =>
      'Withhold bank accounts, OTPs, and ID scans until after formal hiring.',
    'free_email_domain' =>
      'Ask the recruiter to confirm from their official corporate domain.',
    'insecure_url' =>
      'Do not enter personal info on non-HTTPS (http://) application pages.',
    'shortened_url' =>
      'Navigate to the company careers page directly instead of clicking short links.',
    'very_short_listing' =>
      'Request a full written job description with team and reporting details.',
    _ => 'Verify this signal independently with the company’s official team.',
  };

  static String _buildExplanation({
    required JobScanResult result,
    required int highCount,
    required int mediumCount,
    required int lowCount,
  }) {
    if (result.redFlags.isEmpty) {
      return 'No common scam patterns, fee requests, or suspicious sender signals were detected in "${result.jobTitle}". Continue with standard employer verification before submitting sensitive onboarding documents.';
    }

    final parts = <String>[];
    if (highCount > 0) {
      parts.add('$highCount high-severity');
    }
    if (mediumCount > 0) {
      parts.add('$mediumCount medium-severity');
    }
    if (lowCount > 0) {
      parts.add('$lowCount low-severity');
    }
    final summary = parts.join(', ');

    return switch (result.riskLevel) {
      RiskLevel.low =>
        'This offer scored ${result.riskScore}/100 with $summary signal${result.redFlags.length == 1 ? '' : 's'}. Overall risk appears low, but double-check the flagged detail before sharing personal documents.',
      RiskLevel.medium =>
        'This offer scored ${result.riskScore}/100 because JobShield detected $summary warning signal${result.redFlags.length == 1 ? '' : 's'}. Do not share financial details or accept the offer until you independently confirm the recruiter.',
      RiskLevel.high =>
        'This offer scored ${result.riskScore}/100 after triggering $summary warning signal${result.redFlags.length == 1 ? '' : 's'}. It strongly resembles known fraudulent recruitment patterns — disengage safely and report the sender if unsolicited.',
    };
  }

  static List<RiskCategoryBreakdown> _buildCategoryBreakdown(
    List<RedFlag> flags,
  ) {
    final pointsByCategory = <String, int>{};
    final countByCategory = <String, int>{};

    for (final flag in flags) {
      final category = _categoryForFlag(flag.id);
      pointsByCategory[category] = (pointsByCategory[category] ?? 0) + flag.weight;
      countByCategory[category] = (countByCategory[category] ?? 0) + 1;
    }

    final items = pointsByCategory.entries
        .map(
          (entry) => RiskCategoryBreakdown(
            category: entry.key,
            points: entry.value,
            flagCount: countByCategory[entry.key] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.points.compareTo(a.points));

    return items;
  }

  static String _categoryForFlag(String id) => switch (id) {
    'upfront_fee' || 'fake_check_equipment' || 'task_scam' => 'Payments & Fees',
    'sensitive_info' => 'Identity & Data',
    'off_platform_chat' || 'urgency_pressure' => 'Channel & Pressure',
    'free_email_domain' || 'insecure_url' || 'shortened_url' => 'Sender & Link',
    'unrealistic_pay' || 'very_short_listing' => 'Listing Quality',
    _ => 'Other Signals',
  };

  static List<SafetyRecommendationItem> _buildRecommendations(
    RiskLevel level,
    Set<String> ids,
  ) {
    final items = <SafetyRecommendationItem>[];

    if (ids.contains('upfront_fee') || ids.contains('fake_check_equipment')) {
      items.add(
        const SafetyRecommendationItem(
          id: 'refuse_payment',
          title: 'Refuse all fees and check deposits',
          detail:
              'Legitimate employers never ask for registration fees, crypto, gift cards, or vendor equipment purchases.',
          isCritical: true,
        ),
      );
    }

    if (ids.contains('sensitive_info')) {
      items.add(
        const SafetyRecommendationItem(
          id: 'protect_ids',
          title: 'Withhold banking details and OTPs',
          detail:
              'Do not send bank numbers, CVVs, Aadhaar/SSN, or passport scans prior to a signed, verified contract.',
          isCritical: true,
        ),
      );
    }

    if (ids.contains('task_scam')) {
      items.add(
        const SafetyRecommendationItem(
          id: 'avoid_task_scam',
          title: 'Avoid prepaid or rating-task offers',
          detail:
              'Tasks promising payouts to rate apps, watch videos, or recharge balances are common financial traps.',
          isCritical: true,
        ),
      );
    }

    if (ids.contains('off_platform_chat')) {
      items.add(
        SafetyRecommendationItem(
          id: 'stay_on_official_channel',
          title: 'Move communication to official email',
          detail:
              'Request a calendar invite from a corporate email domain rather than interviewing only on Telegram or WhatsApp.',
          isCritical: level == RiskLevel.high,
        ),
      );
    }

    if (ids.contains('free_email_domain')) {
      items.add(
        const SafetyRecommendationItem(
          id: 'verify_domain',
          title: 'Verify the recruiter’s email domain',
          detail:
              'Contact the company directly via its official website to confirm this person actually recruits for them.',
          isCritical: false,
        ),
      );
    }

    if (ids.contains('shortened_url') || ids.contains('insecure_url')) {
      items.add(
        const SafetyRecommendationItem(
          id: 'skip_short_link',
          title: 'Open the official careers portal manually',
          detail:
              'Avoid shortened or non-HTTPS links. Search the company name yourself and locate the posting directly.',
          isCritical: false,
        ),
      );
    }

    items.add(
      const SafetyRecommendationItem(
        id: 'search_reviews',
        title: 'Search company name + "scam" online',
        detail:
            'Look for independent reviews, LinkedIn employee history, and reports from other applicants.',
        isCritical: false,
      ),
    );

    if (level == RiskLevel.high) {
      items.add(
        const SafetyRecommendationItem(
          id: 'block_report',
          title: 'Stop replying and report the sender',
          detail:
              'Flag the message on the job portal or email platform to protect other job seekers.',
          isCritical: true,
        ),
      );
    } else if (items.length < 3) {
      items.add(
        const SafetyRecommendationItem(
          id: 'confirm_written_offer',
          title: 'Confirm full role details in writing',
          detail:
              'Review responsibilities, reporting manager, salary structure, and official start date before sharing IDs.',
          isCritical: false,
        ),
      );
    }

    return items;
  }

  static List<String> _buildDoNotShare(RiskLevel level, Set<String> ids) {
    if (level == RiskLevel.low && ids.isEmpty) return const [];
    final items = <String>['Money / UPI', 'OTPs & Passwords'];
    if (level == RiskLevel.high || ids.contains('sensitive_info')) {
      items.addAll(['Bank Details', 'Gov. ID Scans']);
    } else if (ids.contains('shortened_url') || ids.contains('insecure_url')) {
      items.add('Form Logins');
    }
    return items;
  }
}
