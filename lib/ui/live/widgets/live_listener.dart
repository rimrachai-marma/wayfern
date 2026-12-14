import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/ui/live/view_models/live_viewmodel.dart';

/// Shows the user as online while the app is in front, and marks messages
/// that arrive meanwhile as delivered.
class LiveListener extends ConsumerStatefulWidget {
  const LiveListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LiveListener> createState() => _LiveListenerState();
}

class _LiveListenerState extends ConsumerState<LiveListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _setOnline(false),
      onShow: () => _setOnline(true),
    );
  }

  void _setOnline(bool online) => ref
      .read(liveViewModelProvider(LiveTopics.online).notifier)
      .setOnline(online);

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watched only to keep them running.
    ref
      ..watch(liveViewModelProvider(LiveTopics.online).select((_) => null))
      ..watch(deliveryProvider);
    return widget.child;
  }
}
