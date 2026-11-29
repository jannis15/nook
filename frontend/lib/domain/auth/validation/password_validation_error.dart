/// A password validation error.
enum PasswordValidationError {
  /// The password does not meet the minimum length.
  tooShort,

  /// The password has no lowercase letter.
  missingLowercaseLetter,

  /// The password has no uppercase letter.
  missingUppercaseLetter,

  /// The password has no digit.
  missingDigit,

  /// The password has no supported special character.
  missingSpecialCharacter,
}
