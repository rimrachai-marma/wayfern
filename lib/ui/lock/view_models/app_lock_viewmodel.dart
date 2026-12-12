import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';

/// Not auto-disposed: the lock covers the whole app.
final appLockViewModelProvider =
    NotifierProvider<AppLockViewModel, AppLockState>(AppLockViewModel.new);

/// Whether this device can check a fingerprint at all.
final biometricAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(biometricServiceProvider).isAvailable(),
);

/// [enabled] is the setting; [locked] is whether the lock is covering the app
/// right now.
typedef AppLockState = ({bool enabled, bool locked});

class AppLockViewModel extends Notifier<AppLockState> {
  /// Leaving the app for a moment (a photo picker, a permission box) must not
  /// lock it. Only a longer break does.
  static const grace = Duration(seconds: 30);

  DateTime? _leftAt;

  @override
  AppLockState build() {
    // Starts locked, so opening the app asks for a fingerprint.
    final enabled = ref.read(settingsRepositoryProvider).appLockEnabled;
    return (enabled: enabled, locked: enabled);
  }

  /// Shows the fingerprint prompt. Unlocks the app if it passes.
  Future<bool> unlock() async {
    final passed = await ref
        .read(biometricServiceProvider)
        .authenticate('Unlock Wayfern');
    if (passed) state = (enabled: state.enabled, locked: false);
    return passed;
  }

  /// Turns the lock on or off. Checks the fingerprint first, so a lock cannot
  /// be switched on with a finger that does not work, or off by a stranger.
  /// Returns false, changing nothing, if the check fails.
  Future<bool> setEnabled({required bool value}) async {
    final passed = await ref
        .read(biometricServiceProvider)
        .authenticate(
          value
              ? 'Confirm it is you to turn on the lock'
              : 'Confirm it is you to turn off the lock',
        );
    if (!passed) return false;
    await ref.read(settingsRepositoryProvider).setAppLockEnabled(value: value);
    state = (enabled: value, locked: false);
    return true;
  }

  void appLeft() => _leftAt ??= ref.read(clockProvider)();

  void appReturned() {
    final left = _leftAt;
    _leftAt = null;
    if (left == null || !state.enabled) return;
    if (ref.read(clockProvider)().difference(left) > grace) {
      state = (enabled: true, locked: true);
    }
  }
}
