import 'package:flutter/foundation.dart';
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

/// Owns the user session and notifies listeners when it changes.
abstract class AuthRepository extends ChangeNotifier {
  /// True once [restore] has finished.
  bool get isReady;

  /// True when there is no real backend behind sign in.
  bool get isDemo;

  Account? get account;
  bool get isGuest;
  bool get isSignedIn => account != null || isGuest;

  Future<void> restore();

  Future<Result<void>> signIn(String email, String password);

  /// The value is true when the user must confirm their email first.
  Future<Result<bool>> signUp(SignUpDetails details);

  Future<Result<void>> resetPassword(String email);

  Future<void> continueAsGuest();

  Future<void> signOut();
}
