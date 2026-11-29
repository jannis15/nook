import 'package:flutter_test/flutter_test.dart';
import 'package:nook/domain/auth/validation/password_validation_error.dart';
import 'package:nook/domain/auth/validation/validate_password.dart';

void main() {
  group('validatePassword', () {
    test('returns every unmet password requirement', () {
      expect(validatePassword('short'), const [
        PasswordValidationError.tooShort,
        PasswordValidationError.missingUppercaseLetter,
        PasswordValidationError.missingDigit,
        PasswordValidationError.missingSpecialCharacter,
      ]);
    });

    test('returns no errors for a password that meets every requirement', () {
      expect(validatePassword('SecurePassword1!'), isEmpty);
    });
  });
}
