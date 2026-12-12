import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/utils/result.dart';

final authViewModelProvider =
    NotifierProvider.autoDispose<AuthViewModel, AuthFormState>(
      AuthViewModel.new,
    );

class AuthFormState {
  const AuthFormState({
    this.isRegistering = false,
    this.termsAccepted = false,
    this.passwordHidden = true,
    this.isBusy = false,
  });

  final bool isRegistering;
  final bool termsAccepted;
  final bool passwordHidden;

  /// True while signing in or registering.
  final bool isBusy;

  AuthFormState copyWith({
    bool? isRegistering,
    bool? termsAccepted,
    bool? passwordHidden,
    bool? isBusy,
  }) => AuthFormState(
    isRegistering: isRegistering ?? this.isRegistering,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    passwordHidden: passwordHidden ?? this.passwordHidden,
    isBusy: isBusy ?? this.isBusy,
  );
}

class AuthViewModel extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  AuthRepository get _auth => ref.read(authRepositoryProvider.notifier);

  bool get isDemo => _auth.isDemo;

  Future<Result<void>> signIn(String email, String password) =>
      _whileBusy(() => _auth.signIn(email, password));

  Future<Result<void>> signInWithGoogle() => _auth.signInWithGoogle();

  Future<Result<bool>> signUp(SignUpDetails details) =>
      _whileBusy(() => _auth.signUp(details));

  Future<Result<void>> resetPassword(String email) =>
      _auth.resetPassword(email);

  Future<void> continueAsGuest() => _auth.continueAsGuest();

  void toggleMode() =>
      state = state.copyWith(isRegistering: !state.isRegistering);

  void showSignIn() => state = state.copyWith(isRegistering: false);

  void acceptTerms({required bool accepted}) =>
      state = state.copyWith(termsAccepted: accepted);

  void togglePasswordVisibility() =>
      state = state.copyWith(passwordHidden: !state.passwordHidden);

  Future<T> _whileBusy<T>(Future<T> Function() action) async {
    state = state.copyWith(isBusy: true);
    try {
      return await action();
    } finally {
      // Signing in leaves this screen, which disposes the view model.
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }
}
