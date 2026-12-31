import '../../../../core/router/app_routes.dart';
import '../../domain/entities/search_item.dart';
import 'learning_modules_repository.dart';
import 'legal_awareness_repository.dart';

/// Offline search engine indexing JobShield lessons, Indian legal references,
/// official reporting channels, and scam red-flag indicators.
class GlobalSearchRepository {
  GlobalSearchRepository({
    this.learningRepository = const LearningModulesRepository(),
    this.legalRepository = const LegalAwarenessRepository(),
  });

  final LearningModulesRepository learningRepository;
  final LegalAwarenessRepository legalRepository;

  static const List<String> suggestedQueries = [
    'UPI / Fee',
    'Telegram',
    '1930',
    'BNS 318',
    'Fake Check',
    'Email Domain',
  ];

  List<SearchEntry>? _cachedIndex;

  List<SearchEntry> getAllEntries() {
    if (_cachedIndex != null) return _cachedIndex!;

    final entries = <SearchEntry>[];

    // 1. Lessons from all categorized learning modules
    for (final module in learningRepository.getModules()) {
      for (final lesson in module.lessons) {
        entries.add(
          SearchEntry(
            id: 'lesson_${lesson.id}',
            category: SearchCategory.lesson,
            title: lesson.title,
            subtitle: '${module.title} · ${lesson.summary}',
            badge: '${module.category} · ${lesson.durationMinutes} min',
            route: AppRoutes.moduleDetailPath(module.id),
            keywords: [
              module.category,
              module.title,
              module.difficulty,
              lesson.redFlagExample,
              lesson.safePractice,
            ],
          ),
        );
      }
    }

    // 2. Legal provisions & official reporting references
    for (final law in legalRepository.getIndianLaws()) {
      entries.add(
        SearchEntry(
          id: 'legal_${law.id}',
          category: SearchCategory.legal,
          title: '${law.section} — ${law.title}',
          subtitle: '${law.actName}. ${law.plainSummary}',
          badge: law.legacyReference ?? law.actName,
          route: AppRoutes.legalAwareness,
          keywords: [
            law.actName,
            law.section,
            law.title,
            law.jobScamExample,
            if (law.legacyReference != null) law.legacyReference!,
            'india',
            'law',
            'cybercrime',
          ],
        ),
      );
    }

    for (final channel in legalRepository.getOfficialChannels()) {
      entries.add(
        SearchEntry(
          id: 'channel_${channel.id}',
          category: SearchCategory.legal,
          title: channel.name,
          subtitle: '${channel.contactValue} · ${channel.description}',
          badge: channel.isEmergency ? 'Emergency Help' : 'Official Portal',
          route: AppRoutes.legalAwareness,
          keywords: [
            channel.contactValue,
            channel.whenToUse,
            'report',
            'complaint',
            'helpline',
            'portal',
          ],
        ),
      );
    }

    for (final step in legalRepository.getReportingSteps()) {
      entries.add(
        SearchEntry(
          id: 'step_${step.id}',
          category: SearchCategory.legal,
          title: 'Step ${step.stepNumber}: ${step.title}',
          subtitle: step.detail,
          badge: 'Reporting Guide',
          route: AppRoutes.legalAwareness,
          keywords: ['report', 'evidence', 'fraud', 'cybercrime', 'action'],
        ),
      );
    }

    // 3. Scam indicators detected by JobShield scanners & checkers
    entries.addAll(_scamIndicators);

    _cachedIndex = List.unmodifiable(entries);
    return _cachedIndex!;
  }

  /// Searches indexed entries with category filtering and relevance ranking.
  List<SearchEntry> search({
    String query = '',
    SearchCategory category = SearchCategory.all,
  }) {
    final all = getAllEntries();
    final scoped = category == SearchCategory.all
        ? all
        : all.where((entry) => entry.category == category).toList();

    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return scoped;

    final tokens = normalized
        .split(RegExp(r'[\s,/]+'))
        .where((token) => token.isNotEmpty)
        .toList();

    final scored = <({SearchEntry entry, int score})>[];
    for (final entry in scoped) {
      final score = _relevanceScore(entry, normalized, tokens);
      if (score > 0) {
        scored.add((entry: entry, score: score));
      }
    }

    scored.sort((a, b) {
      final diff = b.score.compareTo(a.score);
      if (diff != 0) return diff;
      return a.entry.title.compareTo(b.entry.title);
    });

    return scored.map((item) => item.entry).toList();
  }

  /// Counts matching entries per category for the current [query].
  Map<SearchCategory, int> countByCategory(String query) {
    final results = <SearchCategory, int>{};
    final allMatches = search(query: query, category: SearchCategory.all);
    results[SearchCategory.all] = allMatches.length;
    results[SearchCategory.lesson] = allMatches
        .where((e) => e.category == SearchCategory.lesson)
        .length;
    results[SearchCategory.legal] = allMatches
        .where((e) => e.category == SearchCategory.legal)
        .length;
    results[SearchCategory.indicator] = allMatches
        .where((e) => e.category == SearchCategory.indicator)
        .length;
    return results;
  }

  int _relevanceScore(
    SearchEntry entry,
    String fullQuery,
    List<String> tokens,
  ) {
    final title = entry.title.toLowerCase();
    final subtitle = entry.subtitle.toLowerCase();
    final badge = entry.badge.toLowerCase();
    final keywords = entry.keywords.join(' ').toLowerCase();

    var score = 0;
    if (title == fullQuery) score += 120;
    if (title.startsWith(fullQuery)) score += 60;
    if (title.contains(fullQuery)) score += 45;
    if (badge.contains(fullQuery)) score += 28;
    if (keywords.contains(fullQuery)) score += 20;
    if (subtitle.contains(fullQuery)) score += 14;

    var matchedTokens = 0;
    for (final token in tokens) {
      var tokenHit = false;
      if (title.contains(token)) {
        score += 22;
        tokenHit = true;
      }
      if (badge.contains(token)) {
        score += 12;
        tokenHit = true;
      }
      if (keywords.contains(token)) {
        score += 8;
        tokenHit = true;
      }
      if (subtitle.contains(token)) {
        score += 6;
        tokenHit = true;
      }
      if (tokenHit) matchedTokens += 1;
    }

    // Require every token to match only when user typed multiple words
    // and full phrase didn't already hit.
    if (tokens.length > 1 && matchedTokens == 0) return 0;
    if (matchedTokens == tokens.length && tokens.length > 1) score += 16;

    return score;
  }

  static final List<SearchEntry> _scamIndicators = [
    SearchEntry(
      id: 'ind_upfront_fee',
      category: SearchCategory.indicator,
      title: 'Upfront payment or registration fee',
      subtitle:
          'Requests for registration, training, security deposit, UPI, gift card, or crypto payments before onboarding.',
      badge: 'High Severity · +38 pts',
      route: AppRoutes.checkerPath('payment'),
      keywords: [
        'fee',
        'upi',
        'deposit',
        'gift card',
        'crypto',
        'bitcoin',
        'payment',
        'wire transfer',
        'money',
      ],
    ),
    SearchEntry(
      id: 'ind_fake_check',
      category: SearchCategory.indicator,
      title: 'Fake check / equipment vendor scam',
      subtitle:
          'Sending a check to deposit and instructing you to pay an "approved vendor" for home office gear.',
      badge: 'High Severity · +36 pts',
      route: AppRoutes.checkerPath('payment'),
      keywords: ['fake check', 'equipment', 'vendor', 'deposit', 'laptop'],
    ),
    SearchEntry(
      id: 'ind_sensitive_info',
      category: SearchCategory.indicator,
      title: 'Premature bank, OTP, or ID request',
      subtitle:
          'Asking for bank details, CVV, OTP, Aadhaar, PAN, SSN, or passport scans prior to a signed offer.',
      badge: 'High Severity · +34 pts',
      route: AppRoutes.scan,
      keywords: [
        'bank',
        'otp',
        'cvv',
        'aadhaar',
        'pan',
        'ssn',
        'passport',
        'identity',
        'privacy',
      ],
    ),
    SearchEntry(
      id: 'ind_task_scam',
      category: SearchCategory.indicator,
      title: 'Prepaid task or app-rating scam',
      subtitle:
          'Offers promising commission for liking YouTube videos, rating apps, or recharging task balances.',
      badge: 'High Severity · +30 pts',
      route: AppRoutes.checkerPath('offer'),
      keywords: ['task', 'recharge', 'youtube', 'rate apps', 'commission'],
    ),
    SearchEntry(
      id: 'ind_off_platform_chat',
      category: SearchCategory.indicator,
      title: 'Off-platform Telegram or WhatsApp interview',
      subtitle:
          'Text-only interviews restricted to encrypted messaging apps to avoid official corporate logs.',
      badge: 'High Severity · +26 pts',
      route: AppRoutes.checkerPath('recruiter'),
      keywords: ['telegram', 'whatsapp', 'signal', 'chat', 'interview'],
    ),
    SearchEntry(
      id: 'ind_unrealistic_pay',
      category: SearchCategory.indicator,
      title: 'Unrealistic pay for minimal effort',
      subtitle:
          'Guaranteed easy income, daily payouts, or unusually high pay advertised with zero experience required.',
      badge: 'Medium Severity · +22 pts',
      route: AppRoutes.checkerPath('offer'),
      keywords: [
        'salary',
        'daily payout',
        'easy money',
        'no experience',
        'guaranteed',
        '500 a day',
      ],
    ),
    SearchEntry(
      id: 'ind_free_email',
      category: SearchCategory.indicator,
      title: 'Personal email domain used by recruiter',
      subtitle:
          'Recruiters writing from @gmail.com, @yahoo.com, or mismatched domains instead of official corporate email.',
      badge: 'Medium Severity · +18 pts',
      route: AppRoutes.checkerPath('recruiter'),
      keywords: [
        'gmail',
        'yahoo',
        'outlook',
        'email domain',
        'spoof',
        'typosquatting',
        'recruiter',
      ],
    ),
    SearchEntry(
      id: 'ind_short_url',
      category: SearchCategory.indicator,
      title: 'Shortened or masked application link',
      subtitle:
          'Links like bit.ly or tinyurl.com hiding the true destination website or phishing form.',
      badge: 'Medium Severity · +16 pts',
      route: AppRoutes.checkerPath('recruiter'),
      keywords: ['bit.ly', 'tinyurl', 'short url', 'link', 'phishing'],
    ),
    SearchEntry(
      id: 'ind_urgency_pressure',
      category: SearchCategory.indicator,
      title: 'High-pressure urgency language',
      subtitle:
          'Phrases like "urgent hiring", "reply within 1 hour", or "instant offer" designed to block verification.',
      badge: 'Medium Severity · +16 pts',
      route: AppRoutes.checkerPath('offer'),
      keywords: ['urgent', 'deadline', '1 hour', 'instant offer', 'pressure'],
    ),
    SearchEntry(
      id: 'ind_http_url',
      category: SearchCategory.indicator,
      title: 'Insecure application link (HTTP)',
      subtitle:
          'Non-HTTPS websites transmit entered applicant details without encryption.',
      badge: 'Low Severity · +10 pts',
      route: AppRoutes.scan,
      keywords: ['http', 'https', 'insecure', 'url', 'website'],
    ),
  ];
}
