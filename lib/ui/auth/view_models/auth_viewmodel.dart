import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';
import 'package:wayfern/utils/command.dart';

class AuthViewModel extends ViewModel {
  AuthViewModel({required AuthRepository authRepository})
    : _auth = authRepository {
    signIn = Command1((c) => _auth.signIn(c.email, c.password));
    signUp = Command1(_auth.signUp);
    resetPassword = Command1(_auth.resetPassword);
  }

  final AuthRepository _auth;
  bool _isRegistering = false;
  bool _termsAccepted = false;
  bool _passwordHidden = true;

  late final Command1<void, ({String email, String password})> signIn;
  late final Command1<bool, SignUpDetails> signUp;
  late final Command1<void, String> resetPassword;

  bool get isDemo => _auth.isDemo;
  bool get isRegistering => _isRegistering;
  bool get termsAccepted => _termsAccepted;
  bool get passwordHidden => _passwordHidden;

  void toggleMode() {
    _isRegistering = !_isRegistering;
    notifyListeners();
  }

  void showSignIn() {
    _isRegistering = false;
    notifyListeners();
  }

  void acceptTerms({required bool accepted}) {
    _termsAccepted = accepted;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _passwordHidden = !_passwordHidden;
    notifyListeners();
  }

  Future<void> continueAsGuest() => _auth.continueAsGuest();
}
