import 'package:nook/domain/auth/validation/password_validation_error.dart';

/// Returns every unmet registration password requirement for [value].
List<PasswordValidationError> validatePassword(String value) {
  final errors = <PasswordValidationError>[];
  if (value.length < 12) {
    errors.add(PasswordValidationError.tooShort);
  }

  if (!RegExp(r'[a-z]').hasMatch(value)) {
    errors.add(PasswordValidationError.missingLowercaseLetter);
  }

  if (!RegExp(r'[A-Z]').hasMatch(value)) {
    errors.add(PasswordValidationError.missingUppercaseLetter);
  }

  if (!RegExp(r'\d').hasMatch(value)) {
    errors.add(PasswordValidationError.missingDigit);
  }

  if (!RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.?]').hasMatch(value)) {
    errors.add(PasswordValidationError.missingSpecialCharacter);
  }

  return errors;
}
