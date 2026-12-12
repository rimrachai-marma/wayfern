import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';

class SettingsRepositoryLocal implements SettingsRepository {
  SettingsRepositoryLocal({required this._storage});

  static const _onboardingKey = 'onboardingDone';
  static const _themeKey = 'themeMode';
  static const _appLockKey = 'appLock';

  final LocalStorageService _storage;

  @override
  bool get onboardingDone => _storage.getBool(_onboardingKey) ?? false;

  @override
  Future<void> completeOnboarding() =>
      _storage.setBool(_onboardingKey, value: true);

  @override
  String? get themeMode => _storage.getString(_themeKey);

  @override
  Future<void> setThemeMode(String mode) => _storage.setString(_themeKey, mode);

  @override
  bool get appLockEnabled => _storage.getBool(_appLockKey) ?? false;

  @override
  Future<void> setAppLockEnabled({required bool value}) =>
      _storage.setBool(_appLockKey, value: value);
}
