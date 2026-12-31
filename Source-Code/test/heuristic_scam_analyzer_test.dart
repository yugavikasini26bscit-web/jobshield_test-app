import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/scanner/data/datasources/heuristic_scam_analyzer.dart';
import 'package:jobshield/features/scanner/domain/entities/job_scan_result.dart';
import 'package:jobshield/features/scanner/domain/repositories/scan_repository.dart';
import 'package:jobshield/features/scanner/domain/usecases/risk_assessment_advisor.dart';

void main() {
  const analyzer = HeuristicScamAnalyzer();

  group('HeuristicScamAnalyzer', () {
    test('flags scam job offer with high risk score and recommendations', () {
      final result = analyzer.analyze(
        const ScanRequest(
          jobTitle: 'Remote Data Entry',
          companyName: 'FastHire',
          recruiterEmail: 'hr@gmail.com',
          sourceUrl: 'http://bit.ly/fake-job',
          description:
              'Urgent hiring! Contact on WhatsApp or Telegram. A registration fee is required and send bank account details.',
        ),
      );

      expect(result.riskLevel, RiskLevel.high);
      expect(result.riskScore, greaterThanOrEqualTo(60));
      expect(result.redFlags, isNotEmpty);

      final report = RiskAssessmentAdvisor.build(result);
      expect(report.riskTierRange, '60–100');
      expect(report.highSeverityCount, greaterThan(0));
      expect(report.categoryBreakdown, isNotEmpty);
      expect(report.doNotShareItems, containsAll(['Money / UPI', 'Bank Details']));
      expect(
        report.recommendations.any((item) => item.id == 'refuse_payment'),
        isTrue,
      );
      expect(
        report.recommendations.any((item) => item.id == 'block_report'),
        isTrue,
      );
    });

    test('detects fake check equipment and task scam patterns', () {
      final checkResult = analyzer.analyze(
        const ScanRequest(
          jobTitle: 'Remote Assistant',
          companyName: 'QuickOps',
          description:
              'We will send a home office check. Deposit the check and buy equipment from our approved vendor.',
        ),
      );
      expect(
        checkResult.redFlags.any((f) => f.id == 'fake_check_equipment'),
        isTrue,
      );

      final taskResult = analyzer.analyze(
        const ScanRequest(
          jobTitle: 'App Reviewer',
          companyName: 'BoostTask',
          description:
              'Simple remote work: rate apps and like YouTube videos for commission per task with recharge balance bonus.',
        ),
      );
      expect(taskResult.redFlags.any((f) => f.id == 'task_scam'), isTrue);
    });

    test('marks detailed legitimate offer as safe with clean explanation', () {
      final result = analyzer.analyze(
        const ScanRequest(
          jobTitle: 'Junior Flutter Developer',
          companyName: 'Acme Software Labs',
          recruiterEmail: 'careers@acmesoftware.com',
          sourceUrl: 'https://careers.acmesoftware.com/roles/flutter-dev',
          description:
              'We are looking for a Junior Flutter Developer to collaborate with our mobile engineering team on cross-platform apps, write unit tests, participate in code reviews, and ship quarterly releases.',
        ),
      );

      expect(result.riskLevel, RiskLevel.low);
      expect(result.riskScore, lessThan(30));
      expect(result.redFlags, isEmpty);

      final report = RiskAssessmentAdvisor.build(result);
      expect(report.riskTierRange, '0–29');
      expect(report.doNotShareItems, isEmpty);
      expect(report.explanation, contains('No common scam patterns'));
    });

    test('applies stricter scoring when strictMode is enabled', () {
      const requestStandard = ScanRequest(
        jobTitle: 'Support Intern',
        companyName: 'BetaCorp',
        recruiterEmail: 'hiring@gmail.com',
        description: 'Part-time support role assisting customers remotely.',
        strictMode: false,
      );
      const requestStrict = ScanRequest(
        jobTitle: 'Support Intern',
        companyName: 'BetaCorp',
        recruiterEmail: 'hiring@gmail.com',
        description: 'Part-time support role assisting customers remotely.',
        strictMode: true,
      );

      final standard = analyzer.analyze(requestStandard);
      final strict = analyzer.analyze(requestStrict);

      expect(strict.riskScore, greaterThan(standard.riskScore));
      expect(
        strict.redFlags.any((f) => f.id == 'very_short_listing'),
        isTrue,
      );
    });
  });
}
