import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

final onboardingViewModelProvider =
    NotifierProvider.autoDispose<OnboardingViewModel, int>(
      OnboardingViewModel.new,
    );

/// The state is the visible page.
class OnboardingViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void showPage(int page) => state = page;

  Future<void> complete() =>
      ref.read(settingsRepositoryProvider).completeOnboarding();
}
