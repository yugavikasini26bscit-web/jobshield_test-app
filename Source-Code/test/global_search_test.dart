import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/features/safety_guide/data/repositories/global_search_repository.dart';
import 'package:jobshield/features/safety_guide/domain/entities/search_item.dart';

void main() {
  final repository = GlobalSearchRepository();

  group('GlobalSearchRepository', () {
    test('indexes lessons, legal topics, and scam indicators', () {
      final counts = repository.countByCategory('');
      expect(counts[SearchCategory.lesson], 12);
      expect(counts[SearchCategory.legal], greaterThanOrEqualTo(10));
      expect(counts[SearchCategory.indicator], greaterThanOrEqualTo(8));
      expect(
        counts[SearchCategory.all],
        counts[SearchCategory.lesson]! +
            counts[SearchCategory.legal]! +
            counts[SearchCategory.indicator]!,
      );
    });

    test('returns relevant ranked matches across all categories', () {
      final telegramResults = repository.search(query: 'telegram');
      expect(telegramResults, isNotEmpty);
      expect(
        telegramResults.any((e) => e.category == SearchCategory.indicator),
        isTrue,
      );
      expect(
        telegramResults.any((e) => e.category == SearchCategory.lesson),
        isTrue,
      );

      final bnsResults = repository.search(
        query: '318',
        category: SearchCategory.legal,
      );
      expect(bnsResults, isNotEmpty);
      expect(bnsResults.first.title, contains('318'));

      final helplineResults = repository.search(query: '1930');
      expect(helplineResults, isNotEmpty);
      expect(helplineResults.first.title, contains('1930'));
      expect(
        helplineResults.any((e) => e.title == 'National Cyber Crime Helpline'),
        isTrue,
      );
    });

    test('filters strictly by selected category', () {
      final indicatorsOnly = repository.search(
        query: 'fee',
        category: SearchCategory.indicator,
      );
      expect(indicatorsOnly, isNotEmpty);
      expect(
        indicatorsOnly.every((e) => e.category == SearchCategory.indicator),
        isTrue,
      );

      final noHits = repository.search(query: 'zzzxxyyunknown');
      expect(noHits, isEmpty);
    });
  });
}
