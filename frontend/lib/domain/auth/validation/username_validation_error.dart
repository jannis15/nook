/// A username validation error.
enum UsernameValidationError {
  /// The username is shorter than the minimum length.
  tooShort,

  /// The username exceeds the maximum length.
  tooLong,

  /// The username has unsupported characters.
  invalidCharacters,
}
