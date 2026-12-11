abstract class SettingsRepository {
  bool get onboardingDone;

  Future<void> completeOnboarding();
}
