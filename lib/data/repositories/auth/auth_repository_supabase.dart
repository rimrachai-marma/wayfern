import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/account.dart';
import 'package:wayfern/utils/result.dart';

class AuthRepositorySupabase extends AuthRepository {
  AuthRepositorySupabase({required this._supabase, required this._storage});

  static const _guestKey = 'isGuest';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  bool _isGuest = false;
  bool _isReady = false;

  @override
  bool get isReady => _isReady;

  @override
  bool get isDemo => false;

  @override
  bool get isGuest => _isGuest;

  @override
  Account? get account {
    final user = _supabase.currentUser;
    if (user == null) return null;
    final email = user.email ?? '';
    return Account(
      name:
          user.userMetadata?['full_name'] as String? ?? email.split('@').first,
      email: email,
    );
  }

  @override
  Future<void> restore() async {
    _isGuest = _storage.getBool(_guestKey) ?? false;
    _isReady = true;
    notifyListeners();
  }

  @override
  Future<Result<void>> signIn(String email, String password) async {
    final result = await Result.guard(() => _supabase.signIn(email, password));
    if (result is Ok) await _leaveGuestMode();
    return result;
  }

  @override
  Future<Result<bool>> signUp(SignUpDetails details) async {
    final result = await Result.guard(() async {
      final response = await _supabase.signUp(details.email, details.password, {
        'full_name': details.name,
        'username': details.username,
        'phone': details.phone,
      });
      return response.session == null;
    });
    if (result case Ok(value: false)) await _leaveGuestMode();
    return result;
  }

  @override
  Future<Result<void>> resetPassword(String email) =>
      Result.guard(() => _supabase.resetPassword(email));

  @override
  Future<void> continueAsGuest() async {
    _isGuest = true;
    await _storage.setBool(_guestKey, value: true);
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    if (_supabase.currentUser != null) await _supabase.signOut();
    await _leaveGuestMode();
  }

  Future<void> _leaveGuestMode() async {
    _isGuest = false;
    await _storage.remove(_guestKey);
    notifyListeners();
  }
}
