import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/section_header.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/lock/view_models/app_lock_viewmodel.dart';
import 'package:wayfern/ui/settings/view_models/settings_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const SectionHeader('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (selection) =>
                  viewModel.setThemeMode(selection.single),
            ),
          ),
          const SectionHeader('Privacy'),
          // Only on phones that can check a fingerprint.
          if (ref.watch(biometricAvailableProvider).value ?? false)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SwitchListTile(
                tileColor: context.colors.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                secondary: Icon(
                  Icons.fingerprint,
                  color: context.colors.primary,
                ),
                title: const Text('Fingerprint lock'),
                subtitle: const Text(
                  'Ask for your fingerprint or phone passcode when the app '
                  'opens.',
                ),
                value: ref.watch(
                  appLockViewModelProvider.select((s) => s.enabled),
                ),
                onChanged: (value) async {
                  final changed = await ref
                      .read(appLockViewModelProvider.notifier)
                      .setEnabled(value: value);
                  if (!changed && context.mounted) {
                    showMessage(
                      context,
                      'Could not confirm it was you. Nothing changed.',
                    );
                  }
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ListTile(
              tileColor: context.colors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Icon(Icons.history, color: context.colors.primary),
              title: const Text('Clear search history'),
              enabled: state.hasSearchHistory,
              onTap: () async {
                await viewModel.clearSearchHistory();
                if (context.mounted) {
                  showMessage(context, 'Search history cleared');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
