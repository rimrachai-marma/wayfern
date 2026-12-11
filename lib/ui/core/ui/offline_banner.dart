import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/view_models/connectivity_viewmodel.dart';

/// A thin notice that only takes up space while offline.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Assume online until we know otherwise.
    final online = ref.watch(isOnlineProvider).value ?? true;
    if (online) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: context.colors.inverseSurface,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_off,
            size: 16,
            color: context.colors.onInverseSurface,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              "You're offline. Showing what's saved.",
              style: TextStyle(
                fontSize: 13,
                color: context.colors.onInverseSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
