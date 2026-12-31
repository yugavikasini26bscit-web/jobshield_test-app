import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/safety_guide/data/repositories/legal_awareness_repository.dart';

void main() {
  const repository = LegalAwarenessRepository();

  group('LegalAwarenessRepository', () {
    test('provides verified Indian law references for employment fraud and cybercrime', () {
      final laws = repository.getIndianLaws();
      expect(laws, isNotEmpty);
      expect(laws.any((law) => law.section == 'Section 318'), isTrue);
      expect(laws.any((law) => law.section == 'Section 319'), isTrue);
      expect(laws.any((law) => law.section == 'Section 66C'), isTrue);
      expect(laws.any((law) => law.section == 'Section 66D'), isTrue);
    });

    test('includes official Indian reporting helpline and portals', () {
      final channels = repository.getOfficialChannels();
      expect(channels.any((c) => c.contactValue == '1930'), isTrue);
      expect(
        channels.any((c) => c.contactValue == 'https://cybercrime.gov.in'),
        isTrue,
      );
      expect(
        channels.any((c) => c.contactValue == 'https://sancharsaathi.gov.in'),
        isTrue,
      );
      expect(
        channels.any((c) => c.contactValue == 'https://www.indiacode.nic.in'),
        isTrue,
      );
    });

    test('provides ordered step-by-step reporting guidance and disclaimer', () {
      final steps = repository.getReportingSteps();
      expect(steps.length, 6);
      expect(steps.first.stepNumber, 1);
      expect(steps.last.stepNumber, 6);
      expect(repository.disclaimer, contains('not formal legal advice'));
    });
  });
}
