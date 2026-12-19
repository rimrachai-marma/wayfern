import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/push_service.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/routing/router.dart';
import 'package:wayfern/routing/routes.dart';

/// Signs this phone up for alerts after login, and opens the right
/// conversation when a notification is tapped. Shows [child] unchanged.
class PushListener extends ConsumerStatefulWidget {
  const PushListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  StreamSubscription<PushTap>? _taps;

  @override
  void initState() {
    super.initState();
    // Runs now if already signed in, and again after every login.
    ref.listenManual(
      authRepositoryProvider.select((auth) => auth.account?.email),
      (_, email) {
        if (email != null) {
          unawaited(ref.read(pushRegistrationProvider).register());
        }
      },
      fireImmediately: true,
    );
    unawaited(_listenForTaps());
  }

  Future<void> _listenForTaps() async {
    final push = ref.read(pushServiceProvider);
    if (!await push.initialize() || !mounted) return;
    _taps = push.taps.listen((tap) => unawaited(_open(tap)));
    // The notification that started the app, if there was one.
    final launched = await push.launchTap();
    if (launched != null) await _open(launched);
  }

  Future<void> _open(PushTap tap) async {
    final router = ref.read(routerProvider);
    // After a cold start the splash screen is still showing and the user is
    // not signed in yet, so wait for the app to be ready before opening.
    for (var i = 0; i < 30 && mounted; i++) {
      final signedIn = ref.read(authRepositoryProvider).account != null;
      final onSplash =
          router.routeInformationProvider.value.uri.path == Routes.splash;
      if (signedIn && !onSplash) {
        final path = switch (tap) {
          OpenThread(:final partnerId, :final partnerName) => Routes.thread(
            partnerId,
            partnerName,
          ),
          OpenCommunity() => Routes.community,
          OpenNotifications() => Routes.notifications,
        };
        unawaited(router.push(path));
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  void dispose() {
    unawaited(_taps?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
