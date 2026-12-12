import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/account.dart';
import 'package:wayfern/utils/result.dart';

class AuthRepositorySupabase extends AuthRepository {
  static const _guestKey = 'isGuest';

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;
  LocalStorageService get _storage => ref.read(localStorageServiceProvider);

  @override
  bool get isDemo => false;

  @override
  AuthState build() {
    // Google sign-in finishes in a browser, so the session arrives later
    // through this stream instead of as the answer to a call.
    final subscription = _supabase.userChanges.listen((user) {
      if (user != null && state.isReady && state.account == null) {
        _leaveGuestMode();
      }
    });
    ref.onDispose(subscription.cancel);
    return const AuthState();
  }

  @override
  Future<void> restore() async {
    state = AuthState(
      isReady: true,
      account: _account(),
      isGuest: _storage.getBool(_guestKey) ?? false,
    );
  }

  @override
  Future<Result<void>> signIn(String email, String password) async {
    final result = await Result.guard(() => _supabase.signIn(email, password));
    if (result is Ok) await _leaveGuestMode();
    return result;
  }

  @override
  Future<Result<void>> signInWithGoogle() =>
      Result.guard(_supabase.signInWithGoogle);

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
    await _storage.setBool(_guestKey, value: true);
    state = AuthState(isReady: true, account: _account(), isGuest: true);
  }

  @override
  Future<void> signOut() async {
    if (_supabase.currentUser != null) {
      // Stop alerts for this account on this phone before leaving it.
      await ref.read(pushRegistrationProvider).unregister();
      await _supabase.signOut();
    }
    await _leaveGuestMode();
  }

  Future<void> _leaveGuestMode() async {
    await _storage.remove(_guestKey);
    state = AuthState(isReady: true, account: _account());
  }

  Account? _account() {
    final user = _supabase.currentUser;
    if (user == null) return null;
    final email = user.email ?? '';
    return Account(
      name:
          user.userMetadata?['full_name'] as String? ?? email.split('@').first,
      email: email,
    );
  }
}
