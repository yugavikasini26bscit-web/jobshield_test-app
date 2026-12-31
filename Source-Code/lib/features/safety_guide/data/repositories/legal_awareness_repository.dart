import '../../domain/entities/legal_awareness_item.dart';

/// Curated offline repository providing simple legal awareness about employment
/// fraud and cybercrime under Indian law, with official reporting channels.
class LegalAwarenessRepository {
  const LegalAwarenessRepository();

  String get disclaimer =>
      'JobShield provides simple educational legal awareness for job seekers — not formal legal advice. '
      'For case-specific legal action, consult a qualified advocate or approach your local cybercrime police station.';

  List<LegalReference> getIndianLaws() => const [
    LegalReference(
      id: 'bns_318',
      actName: 'Bharatiya Nyaya Sanhita (BNS), 2023',
      section: 'Section 318',
      legacyReference: 'Formerly IPC Sections 415 / 420',
      title: 'Cheating & Dishonest Inducement',
      plainSummary:
          'Covers deceiving someone to make them pay money, transfer property, or act in a way that causes financial loss.',
      jobScamExample:
          'Charging a fake "registration", "training", or "security deposit" fee by promising a guaranteed job offer.',
    ),
    LegalReference(
      id: 'bns_319',
      actName: 'Bharatiya Nyaya Sanhita (BNS), 2023',
      section: 'Section 319',
      legacyReference: 'Formerly IPC Sections 416 / 419',
      title: 'Cheating by Personation',
      plainSummary:
          'Applies when someone pretends to be another real person, recruiter, or representative of a legitimate company.',
      jobScamExample:
          'Posing as an HR manager of a reputed IT company to collect documents or interview fees.',
    ),
    LegalReference(
      id: 'bns_336_340',
      actName: 'Bharatiya Nyaya Sanhita (BNS), 2023',
      section: 'Sections 336 & 340',
      legacyReference: 'Formerly IPC Sections 463 / 465 / 471',
      title: 'Forgery & Forged Documents',
      plainSummary:
          'Prohibits creating false documents or electronic records and knowingly using fake documents as genuine.',
      jobScamExample:
          'Sending fabricated offer letters, fake appointment letters, or forged company logos and signatures.',
    ),
    LegalReference(
      id: 'it_66c',
      actName: 'Information Technology Act, 2000',
      section: 'Section 66C',
      title: 'Identity Theft',
      plainSummary:
          'Punishes fraudulent or dishonest use of another person’s electronic signature, password, or unique identification feature.',
      jobScamExample:
          'Misusing Aadhaar/PAN details, bank OTPs, or email credentials collected during a fake onboarding form.',
    ),
    LegalReference(
      id: 'it_66d',
      actName: 'Information Technology Act, 2000',
      section: 'Section 66D',
      title: 'Online Cheating by Personation',
      plainSummary:
          'Penalizes using a computer, phone, website, or messaging app to impersonate someone and cheat applicants online.',
      jobScamExample:
          'Running look-alike careers portals, spoofed recruiter emails, or Telegram/WhatsApp job scams.',
    ),
  ];

  List<ReportingChannel> getOfficialChannels() => const [
    ReportingChannel(
      id: 'helpline_1930',
      name: 'National Cyber Crime Helpline',
      contactValue: '1930',
      whenToUse: 'Call immediately if money was sent',
      description:
          '24×7 toll-free helpline managed under I4C (Ministry of Home Affairs). Reporting fast improves the chance of freezing fraudulent transfers.',
      isEmergency: true,
    ),
    ReportingChannel(
      id: 'cybercrime_portal',
      name: 'National Cyber Crime Reporting Portal',
      contactValue: 'https://cybercrime.gov.in',
      whenToUse: 'File & track online complaints',
      description:
          'Official Government of India portal to report employment fraud, phishing links, fake offer letters, and financial cybercrime.',
      isEmergency: true,
    ),
    ReportingChannel(
      id: 'sanchar_saathi',
      name: 'Sanchar Saathi (Chakshu)',
      contactValue: 'https://sancharsaathi.gov.in',
      whenToUse: 'Report scam calls, SMS, or WhatsApp numbers',
      description:
          'Department of Telecommunications initiative to flag suspected fraud phone numbers and phishing messages.',
    ),
    ReportingChannel(
      id: 'india_code',
      name: 'India Code — Official Law Repository',
      contactValue: 'https://www.indiacode.nic.in',
      whenToUse: 'Read official bare acts',
      description:
          'Official government digital repository hosting the full text of the IT Act, 2000 and BNS, 2023.',
    ),
  ];

  List<ReportingStep> getReportingSteps() => const [
    ReportingStep(
      id: 'stop_contact',
      stepNumber: 1,
      title: 'Stop replying and pause payments',
      detail:
          'Do not send any further money, OTPs, bank details, or identity documents once you suspect fraud.',
    ),
    ReportingStep(
      id: 'save_evidence',
      stepNumber: 2,
      title: 'Preserve all digital evidence',
      detail:
          'Take clear screenshots of chats, emails, phone numbers, job URLs, and fake offer letters without editing them.',
    ),
    ReportingStep(
      id: 'collect_payment_proof',
      stepNumber: 3,
      title: 'Gather bank & UPI transaction records',
      detail:
          'Save UTR numbers, UPI transaction IDs, account numbers, payment timestamps, and SMS/email alerts.',
    ),
    ReportingStep(
      id: 'call_1930',
      stepNumber: 4,
      title: 'Call 1930 & alert your bank immediately',
      detail:
          'If you lost money, call 1930 within the golden hour and notify your bank or UPI app to flag the recipient account.',
    ),
    ReportingStep(
      id: 'file_portal_complaint',
      stepNumber: 5,
      title: 'File on cybercrime.gov.in',
      detail:
          'Submit a detailed complaint with your saved evidence and keep the acknowledgment number for tracking.',
    ),
    ReportingStep(
      id: 'report_number',
      stepNumber: 6,
      title: 'Report scam contacts on Sanchar Saathi',
      detail:
          'Flag fraudulent numbers or SMS links on Chakshu (sancharsaathi.gov.in) to help warn other citizens.',
    ),
  ];
}
