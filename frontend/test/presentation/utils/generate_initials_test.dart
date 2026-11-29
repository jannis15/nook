import 'package:flutter_test/flutter_test.dart';
import 'package:nook/presentation/utils/generate_initials.dart';

void main() {
  group('generateInitials', () {
    test('returns fallback for blank values', () {
      expect(generateInitials(''), '?');
      expect(generateInitials('   '), '?');
    });

    test('returns first initial for one word', () {
      expect(generateInitials('Jannis'), 'J');
      expect(generateInitials(' jannis '), 'J');
    });

    test('returns initials for the first two words', () {
      expect(generateInitials('Jannis Nook'), 'JN');
      expect(generateInitials('Jannis van Nook'), 'JV');
      expect(generateInitials('jannis   nook'), 'JN');
    });
  });
}
