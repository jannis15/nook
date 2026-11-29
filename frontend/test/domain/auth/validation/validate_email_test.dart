import 'package:flutter_test/flutter_test.dart';
import 'package:nook/domain/auth/validation/email_validation_error.dart';
import 'package:nook/domain/auth/validation/validate_email.dart';

void main() {
  group('validateEmail', () {
    test('returns empty error when email is blank', () {
      expect(validateEmail(''), EmailValidationError.empty);
      expect(validateEmail('   '), EmailValidationError.empty);
    });

    test('returns invalid error when email format is invalid', () {
      expect(validateEmail('user'), EmailValidationError.invalid);
      expect(validateEmail('user@'), EmailValidationError.invalid);
      expect(validateEmail('user@example'), EmailValidationError.invalid);
      expect(validateEmail('@example.com'), EmailValidationError.invalid);
      expect(validateEmail('user@.com'), EmailValidationError.invalid);
      expect(validateEmail('user name@example.com'), EmailValidationError.invalid);
      expect(validateEmail('user@example .com'), EmailValidationError.invalid);
    });

    test('returns null when email format is valid', () {
      expect(validateEmail('user@example.com'), isNull);
      expect(validateEmail('first.last@example.co.uk'), isNull);
      expect(validateEmail(' user@example.com '), isNull);
    });
  });
}
