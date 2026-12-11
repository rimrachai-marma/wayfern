import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';

class SettingsRepositoryLocal implements SettingsRepository {
  SettingsRepositoryLocal({required this._storage});

  static const _onboardingKey = 'onboardingDone';

  final LocalStorageService _storage;

  @override
  bool get onboardingDone => _storage.getBool(_onboardingKey) ?? false;

  @override
  Future<void> completeOnboarding() =>
      _storage.setBool(_onboardingKey, value: true);
}
