import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';
import 'package:wayfern/utils/command.dart';
import 'package:wayfern/utils/result.dart';

class OnboardingViewModel extends ViewModel {
  OnboardingViewModel({required SettingsRepository settingsRepository})
    : _settings = settingsRepository;

  final SettingsRepository _settings;
  int _page = 0;

  int get page => _page;

  void showPage(int page) {
    _page = page;
    notifyListeners();
  }

  late final complete = Command0<void>(() async {
    await _settings.completeOnboarding();
    return const Result.ok(null);
  });
}
