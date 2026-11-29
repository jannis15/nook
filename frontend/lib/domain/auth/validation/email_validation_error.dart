/// An email address validation error.
enum EmailValidationError {
  /// No email address was supplied.
  empty,

  /// The supplied value is not a valid email address.
  invalid,
}
