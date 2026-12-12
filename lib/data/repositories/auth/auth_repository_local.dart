import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/account.dart';
import 'package:wayfern/utils/result.dart';

/// Demo sign in: any well-formed credentials work and no password is stored.
class AuthRepositoryLocal extends AuthRepository {
  static const _nameKey = 'name';
  static const _emailKey = 'email';
  static const _guestKey = 'isGuest';

  LocalStorageService get _storage => ref.read(localStorageServiceProvider);

  @override
  bool get isDemo => true;

  @override
  AuthState build() => const AuthState();

  @override
  Future<void> restore() async {
    final email = _storage.getString(_emailKey);
    state = AuthState(
      isReady: true,
      account: email == null
          ? null
          : Account(name: _storage.getString(_nameKey) ?? '', email: email),
      isGuest: _storage.getBool(_guestKey) ?? false,
    );
  }

  @override
  Future<Result<void>> signIn(String email, String password) async {
    await _save(Account(name: email.split('@').first, email: email));
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> signInWithGoogle() async =>
      Result.error(Exception('Google sign-in needs Supabase to be connected'));

  @override
  Future<Result<bool>> signUp(SignUpDetails details) async {
    await _save(Account(name: details.name, email: details.email));
    return const Result.ok(false);
  }

  @override
  Future<Result<void>> resetPassword(String email) async =>
      Result.error(Exception('Password reset needs Supabase to be connected'));

  @override
  Future<void> continueAsGuest() async {
    await _storage.setBool(_guestKey, value: true);
    state = AuthState(isReady: true, account: state.account, isGuest: true);
  }

  @override
  Future<void> signOut() async {
    await _storage.remove(_nameKey);
    await _storage.remove(_emailKey);
    await _storage.remove(_guestKey);
    state = const AuthState(isReady: true);
  }

  Future<void> _save(Account account) async {
    await _storage.setString(_nameKey, account.name);
    await _storage.setString(_emailKey, account.email);
    await _storage.remove(_guestKey);
    state = AuthState(isReady: true, account: account);
  }
}
