import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/account.dart';
import 'package:wayfern/utils/result.dart';

/// Details collected by the registration form.
typedef SignUpDetails = ({
  String name,
  String username,
  String email,
  String phone,
  String password,
});

/// The user session.
class AuthState {
  const AuthState({this.isReady = false, this.account, this.isGuest = false});

  /// True once [AuthRepository.restore] has finished.
  final bool isReady;
  final Account? account;
  final bool isGuest;

  bool get isSignedIn => account != null || isGuest;
}

/// Owns the user session.
abstract class AuthRepository extends Notifier<AuthState> {
  /// True when there is no real backend behind sign in.
  bool get isDemo;

  Future<void> restore();

  Future<Result<void>> signIn(String email, String password);

  /// Opens Google's sign-in page. Returns once the page is opened; the account
  /// appears in [state] later, when the user comes back.
  Future<Result<void>> signInWithGoogle();

  /// The value is true when the user must confirm their email first.
  Future<Result<bool>> signUp(SignUpDetails details);

  Future<Result<void>> resetPassword(String email);

  Future<void> continueAsGuest();

  Future<void> signOut();
}
