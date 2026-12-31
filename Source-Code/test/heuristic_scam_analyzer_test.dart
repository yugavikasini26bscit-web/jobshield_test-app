import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/scanner/data/datasources/heuristic_scam_analyzer.dart';
import 'package:jobshield/features/scanner/domain/entities/job_scan_result.dart';
import 'package:jobshield/features/scanner/domain/repositories/scan_repository.dart';

void main() {
  const analyzer = HeuristicScamAnalyzer();

  group('HeuristicScamAnalyzer', () {
    test('flags scam job offer with high risk score', () {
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
    });

    test('marks detailed legitimate offer as safe', () {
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
    });
  });
}
