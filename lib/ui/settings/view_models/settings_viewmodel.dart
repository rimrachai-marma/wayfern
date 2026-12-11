import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

/// Not auto-disposed: the whole app watches the theme.
final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, SettingsState>(SettingsViewModel.new);

typedef SettingsState = ({ThemeMode themeMode, bool hasSearchHistory});

class SettingsViewModel extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final saved = ref.watch(settingsRepositoryProvider).themeMode;
    ref.listen(
      historyRepositoryProvider,
      (_, history) => state = (
        themeMode: state.themeMode,
        hasSearchHistory: history.searches.isNotEmpty,
      ),
    );
    return (
      themeMode: ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system,
      hasSearchHistory: ref.read(historyRepositoryProvider).searches.isNotEmpty,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = (themeMode: mode, hasSearchHistory: state.hasSearchHistory);
    await ref.read(settingsRepositoryProvider).setThemeMode(mode.name);
  }

  Future<void> clearSearchHistory() =>
      ref.read(historyRepositoryProvider.notifier).clearSearches();
}
