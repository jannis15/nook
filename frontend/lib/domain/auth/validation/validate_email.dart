import 'package:nook/domain/auth/validation/email_validation_error.dart';

/// Returns an error for [value], or `null` when it is a valid email address.
EmailValidationError? validateEmail(String value) {
  final email = value.trim();

  if (email.isEmpty) {
    return EmailValidationError.empty;
  }

  final isValidEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!isValidEmail) {
    return EmailValidationError.invalid;
  }

  return null;
}
