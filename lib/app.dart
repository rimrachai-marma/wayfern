import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/router.dart';
import 'package:wayfern/ui/core/themes/app_theme.dart';
import 'package:wayfern/ui/core/ui/app_scroll_behavior.dart';
import 'package:wayfern/ui/live/widgets/live_listener.dart';
import 'package:wayfern/ui/lock/widgets/lock_gate.dart';
import 'package:wayfern/ui/push/widgets/push_listener.dart';
import 'package:wayfern/ui/settings/view_models/settings_viewmodel.dart';

class WayfernApp extends ConsumerWidget {
  const WayfernApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Wayfern',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ref.watch(
        settingsViewModelProvider.select((s) => s.themeMode),
      ),
      routerConfig: ref.watch(routerProvider),
      scrollBehavior: const AppScrollBehavior(),
      // Keep a phone-sized column on wide screens such as desktop browsers.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFA7C7C7),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ClipRect(
              child: LiveListener(
                child: PushListener(
                  child: LockGate(child: child ?? const SizedBox.shrink()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
