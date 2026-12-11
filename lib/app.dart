import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wayfern/routing/router.dart';
import 'package:wayfern/ui/core/themes/app_theme.dart';
import 'package:wayfern/ui/core/ui/app_scroll_behavior.dart';

class WayfernApp extends StatefulWidget {
  const WayfernApp({super.key});

  @override
  State<WayfernApp> createState() => _WayfernAppState();
}

class _WayfernAppState extends State<WayfernApp> {
  late final GoRouter _router = createRouter(
    authRepository: context.read(),
    settingsRepository: context.read(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Wayfern',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: _router,
      scrollBehavior: const AppScrollBehavior(),
      // Keep a phone-sized column on wide screens such as desktop browsers.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFA7C7C7),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
