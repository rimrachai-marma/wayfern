import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/domain/models/account.dart';
import 'package:wayfern/utils/result.dart';

/// Demo sign in: any well-formed credentials work and no password is stored.
class AuthRepositoryLocal extends AuthRepository {
  AuthRepositoryLocal({required this._storage});

  static const _nameKey = 'name';
  static const _emailKey = 'email';
  static const _guestKey = 'isGuest';

  final LocalStorageService _storage;
  Account? _account;
  bool _isGuest = false;
  bool _isReady = false;

  @override
  bool get isReady => _isReady;

  @override
  bool get isDemo => true;

  @override
  Account? get account => _account;

  @override
  bool get isGuest => _isGuest;

  @override
  Future<void> restore() async {
    final email = _storage.getString(_emailKey);
    if (email != null) {
      _account = Account(
        name: _storage.getString(_nameKey) ?? '',
        email: email,
      );
    }
    _isGuest = _storage.getBool(_guestKey) ?? false;
    _isReady = true;
    notifyListeners();
  }

  @override
  Future<Result<void>> signIn(String email, String password) async {
    await _save(Account(name: email.split('@').first, email: email));
    return const Result.ok(null);
  }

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
    _isGuest = true;
    await _storage.setBool(_guestKey, value: true);
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    _account = null;
    _isGuest = false;
    await _storage.remove(_nameKey);
    await _storage.remove(_emailKey);
    await _storage.remove(_guestKey);
    notifyListeners();
  }

  Future<void> _save(Account account) async {
    _account = account;
    _isGuest = false;
    await _storage.setString(_nameKey, account.name);
    await _storage.setString(_emailKey, account.email);
    await _storage.remove(_guestKey);
    notifyListeners();
  }
}
