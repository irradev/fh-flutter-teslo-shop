// 1 - State de este provider
import 'package:flutter_riverpod/legacy.dart';
import 'package:formz/formz.dart';
import '../../../shared/shared.dart';

import 'auth_provider.dart';

class LoginFormState {
  final bool isPosting;
  final bool isFormPosted;
  final bool isValidForm;
  final Email email;
  final Password password;

  LoginFormState({
    this.isPosting = false,
    this.isFormPosted = false,
    this.isValidForm = false,
    this.email = const Email.pure(),
    this.password = const Password.pure(),
  });

  LoginFormState copyWith({
    bool? isPosting,
    bool? isFormPosted,
    bool? isValidForm,
    Email? email,
    Password? password,
  }) {
    return LoginFormState(
      isPosting: isPosting ?? this.isPosting,
      isFormPosted: isFormPosted ?? this.isFormPosted,
      isValidForm: isValidForm ?? this.isValidForm,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  @override
  String toString() {
    return '''
      LoginFormState(
        isPosting: $isPosting, 
        isFormPosted: $isFormPosted,
        isValidForm: $isValidForm, 
        email: $email, 
        password: $password
      )''';
  }
}

// 2 - Como implementamos un notifier
class LoginFormNotifier extends StateNotifier<LoginFormState> {
  final Function(String, String) loginUserCallback;

  LoginFormNotifier({required this.loginUserCallback})
      : super(LoginFormState());

  onEmailChange(String value) {
    final newEmail = Email.dirty(value);

    state = state.copyWith(
        email: newEmail,
        isValidForm: Formz.validate([
          newEmail,
          state.password,
        ]));
  }

  onPasswordChange(String value) {
    final newPassword = Password.dirty(value);

    state = state.copyWith(
        password: newPassword,
        isValidForm: Formz.validate([
          state.email,
          newPassword,
        ]));
  }

  onFormSubmit() async {
    _touchedEveryField();

    if (!state.isValidForm) return;

    state = state.copyWith(isPosting: true);
    await loginUserCallback(state.email.value, state.password.value);
    state = state.copyWith(isPosting: false);
  }

  _touchedEveryField() {
    final email = Email.dirty(state.email.value);
    final password = Password.dirty(state.password.value);

    state = state.copyWith(
        isFormPosted: true,
        email: email,
        password: password,
        isValidForm: Formz.validate([
          email,
          password,
        ]));
  }
}

// 3 - StateNotifierProvider - se consume desde afuera
final loginFormProvider =
    StateNotifierProvider.autoDispose<LoginFormNotifier, LoginFormState>((ref) {
  final loginUserCallback = ref.watch(authProvider.notifier).loginUser;
  return LoginFormNotifier(
    loginUserCallback: loginUserCallback,
  );
});
