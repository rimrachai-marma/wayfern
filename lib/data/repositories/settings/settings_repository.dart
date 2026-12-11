abstract class SettingsRepository {
  bool get onboardingDone;

  Future<void> completeOnboarding();

  /// "system", "light" or "dark". Null until the user picks one.
  String? get themeMode;

  Future<void> setThemeMode(String mode);
}
