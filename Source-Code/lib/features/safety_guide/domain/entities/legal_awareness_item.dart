/// Represents a relevant legal provision explaining employment fraud or cybercrime.
class LegalReference {
  const LegalReference({
    required this.id,
    required this.actName,
    required this.section,
    required this.title,
    required this.plainSummary,
    required this.jobScamExample,
    this.legacyReference,
  });

  final String id;
  final String actName;
  final String section;
  final String title;
  final String plainSummary;
  final String jobScamExample;
  final String? legacyReference;
}

/// Official government helpline, portal, or reference website.
class ReportingChannel {
  const ReportingChannel({
    required this.id,
    required this.name,
    required this.contactValue,
    required this.whenToUse,
    required this.description,
    this.isEmergency = false,
  });

  final String id;
  final String name;
  final String contactValue;
  final String whenToUse;
  final String description;
  final bool isEmergency;
}

/// Actionable step users can check off when reporting employment fraud.
class ReportingStep {
  const ReportingStep({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.detail,
  });

  final String id;
  final int stepNumber;
  final String title;
  final String detail;
}
