import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/scanner/domain/entities/job_scan_result.dart';
import 'package:jobshield/features/scanner/domain/usecases/specialized_scam_checker.dart';

void main() {
  const checker = SpecializedScamChecker();

  group('SpecializedScamChecker', () {
    test('flags suspicious payment methods, amount, fee language, and urgency', () {
      final result = checker.checkPayment(
        const PaymentCheckInput(
          paymentMethod: PaymentMethodType.giftCard,
          amountRequested: '1500',
          hasUrgency: true,
          messageText:
              'Please pay a refundable registration fee via gift card today.',
        ),
      );

      expect(result.riskLevel, RiskLevel.high);
      expect(result.riskScore, greaterThanOrEqualTo(60));
      expect(result.findings.any((f) => f.id == 'pay_gift_card'), isTrue);
      expect(result.findings.any((f) => f.id == 'pay_nonzero_amount'), isTrue);
      expect(result.findings.any((f) => f.id == 'pay_fee_keyword'), isTrue);
      expect(result.findings.any((f) => f.id == 'pay_urgency'), isTrue);
    });

    test('returns low risk for clean payment check', () {
      final result = checker.checkPayment(
        const PaymentCheckInput(
          paymentMethod: PaymentMethodType.none,
          messageText: 'No fees are required at any stage of hiring.',
        ),
      );

      expect(result.riskLevel, RiskLevel.low);
      expect(result.findings, isEmpty);
    });

    test('flags fake recruiter with messaging app, domain mismatch, and short URL', () {
      final result = checker.checkRecruiter(
        const RecruiterCheckInput(
          recruiterName: 'HR Team 2026',
          companyName: 'Google',
          recruiterEmail: 'hiring@randomjobs.xyz',
          companyWebsite: 'http://bit.ly/fake-careers',
          channel: RecruiterChannel.messagingApp,
        ),
      );

      expect(result.riskLevel, RiskLevel.high);
      expect(result.findings.any((f) => f.id == 'rec_messaging_app'), isTrue);
      expect(result.findings.any((f) => f.id == 'rec_domain_mismatch'), isTrue);
      expect(result.findings.any((f) => f.id == 'rec_short_url'), isTrue);
      expect(result.findings.any((f) => f.id == 'rec_generic_name'), isTrue);
    });

    test('marks verified corporate recruiter as low risk', () {
      final result = checker.checkRecruiter(
        const RecruiterCheckInput(
          recruiterName: 'Priya Nair',
          companyName: 'Acme Software Labs',
          recruiterEmail: 'priya.nair@acmesoftware.com',
          companyWebsite: 'https://acmesoftware.com/careers',
          channel: RecruiterChannel.corporateEmail,
        ),
      );

      expect(result.riskLevel, RiskLevel.low);
      expect(result.findings, isEmpty);
    });

    test('flags unrealistic offer with no interview, guaranteed income, and hype', () {
      final result = checker.checkOffer(
        const OfferCheckInput(
          roleTitle: 'Easy Remote Assistant',
          offeredSalary: '\$500/day',
          hoursPerWeek: '5',
          noInterview: true,
          guaranteedIncome: true,
          messageText: 'No experience required! Easy money and daily payout.',
        ),
      );

      expect(result.riskLevel, RiskLevel.high);
      expect(result.findings.any((f) => f.id == 'offer_no_interview'), isTrue);
      expect(
        result.findings.any((f) => f.id == 'offer_guaranteed_income'),
        isTrue,
      );
      expect(result.findings.any((f) => f.id == 'offer_excessive_pay'), isTrue);
      expect(result.findings.any((f) => f.id == 'offer_minimal_hours'), isTrue);
      expect(result.findings.any((f) => f.id == 'offer_hype_language'), isTrue);
    });
  });
}
