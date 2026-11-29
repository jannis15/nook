import 'package:nook/domain/auth/validation/username_validation_error.dart';

/// Returns every unmet username requirement for [value].
List<UsernameValidationError> validateUsername(String value) {
  final errors = <UsernameValidationError>[];
  if (value.length < 3) {
    errors.add(UsernameValidationError.tooShort);
  }

  if (value.length > 30) {
    errors.add(UsernameValidationError.tooLong);
  }

  if (!RegExp(r'^[a-z0-9_]+$').hasMatch(value)) {
    errors.add(UsernameValidationError.invalidCharacters);
  }

  return errors;
}
