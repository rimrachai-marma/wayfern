abstract class SettingsRepository {
  bool get onboardingDone;

  Future<void> completeOnboarding();

  /// "system", "light" or "dark". Null until the user picks one.
  String? get themeMode;

  Future<void> setThemeMode(String mode);

  /// Whether the app asks for a fingerprint when it opens.
  bool get appLockEnabled;

  Future<void> setAppLockEnabled({required bool value});
}
