import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:nook/domain/auth/entities/registration_failure.dart';
import 'package:nook/domain/auth/use_cases/register_use_case.dart';
import 'package:nook/domain/auth/validation/email_validation_error.dart';
import 'package:nook/domain/auth/validation/password_validation_error.dart';
import 'package:nook/domain/auth/validation/username_validation_error.dart';
import 'package:nook/domain/auth/validation/validate_email.dart';
import 'package:nook/domain/auth/validation/validate_password.dart';
import 'package:nook/domain/auth/validation/validate_username.dart';
import 'package:nook/presentation/auth/registration/registration_presentation_event.dart';
import 'package:nook/presentation/auth/registration/registration_state.dart';

/// Manages account details and submission state for the registration form.
class RegistrationCubit extends Cubit<RegistrationState>
    with BlocPresentationMixin<RegistrationState, RegistrationPresentationEvent> {
  /// Default constructor.
  RegistrationCubit({required RegisterUseCase register}) : _register = register, super(const RegistrationState());

  final RegisterUseCase _register;

  /// Updates the username input with [value].
  void usernameChanged(String value) {
    final username = value.trim();
    emit(
      _stateWith(
        username: username,
        usernameErrors: state.usernameErrors.isEmpty ? const [] : validateUsername(username),
        updateUsernameErrors: true,
      ),
    );
  }

  /// Updates the email input with [value].
  void emailChanged(String value) {
    final email = value.trim();
    emit(
      _stateWith(
        email: email,
        emailError: state.emailError == null ? null : validateEmail(email),
        updateEmailError: true,
      ),
    );
  }

  /// Updates the password input with [value].
  void passwordChanged(String value) {
    emit(
      _stateWith(
        password: value,
        passwordErrors: state.passwordErrors.isEmpty ? const [] : validatePassword(value),
        updatePasswordErrors: true,
      ),
    );
  }

  /// Validates and submits the current account details.
  Future<void> submit() async {
    if (state.isSubmitting) {
      return;
    }

    final usernameErrors = validateUsername(state.username);
    final emailError = validateEmail(state.email);
    final passwordErrors = validatePassword(state.password);
    final nextState = _stateWith(
      usernameErrors: usernameErrors,
      emailError: emailError,
      passwordErrors: passwordErrors,
      updateEmailError: true,
      updatePasswordErrors: true,
      updateUsernameErrors: true,
    );
    emit(nextState);

    if (!nextState.isValid) {
      return;
    }

    emit(_stateWith(isSubmitting: true));
    final result = await _register(username: nextState.username, email: nextState.email, password: nextState.password);
    switch (result) {
      case Success():
        emit(_stateWith(isSubmitting: false));
        emitPresentation(const RegistrationCompleted());
      case Error(:final error):
        emit(_stateWith(isSubmitting: false));
        switch (error) {
          case UsernameUnavailableRegistrationFailure():
            emitPresentation(const RegistrationUsernameUnavailable());
          case EmailAlreadyRegisteredRegistrationFailure():
            emitPresentation(const RegistrationEmailAlreadyRegistered());
          case UnknownRegistrationFailure():
            emitPresentation(const RegistrationSubmissionFailed());
        }
    }
  }

  RegistrationState _stateWith({
    String? username,
    String? email,
    String? password,
    List<UsernameValidationError>? usernameErrors,
    bool updateUsernameErrors = false,
    EmailValidationError? emailError,
    bool updateEmailError = false,
    List<PasswordValidationError>? passwordErrors,
    bool updatePasswordErrors = false,
    bool? isSubmitting,
  }) {
    return RegistrationState(
      username: username ?? state.username,
      email: email ?? state.email,
      password: password ?? state.password,
      usernameErrors: updateUsernameErrors ? usernameErrors ?? const [] : state.usernameErrors,
      emailError: updateEmailError ? emailError : state.emailError,
      passwordErrors: updatePasswordErrors ? passwordErrors ?? const [] : state.passwordErrors,
      isSubmitting: isSubmitting ?? state.isSubmitting,
    );
  }
}
