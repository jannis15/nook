import 'package:flutter_test/flutter_test.dart';
import 'package:nook/domain/auth/validation/username_validation_error.dart';
import 'package:nook/domain/auth/validation/validate_username.dart';

void main() {
  group('validateUsername', () {
    test('returns every unmet username requirement', () {
      expect(validateUsername('Ja'), const [
        UsernameValidationError.tooShort,
        UsernameValidationError.invalidCharacters,
      ]);
    });

    test('returns no errors for a valid username', () {
      expect(validateUsername('jannis_12'), isEmpty);
    });
  });
}
