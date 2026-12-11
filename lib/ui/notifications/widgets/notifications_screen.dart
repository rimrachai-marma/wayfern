import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/app_notification.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/notifications/view_models/notifications_viewmodel.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(NotificationKind kind) => switch (kind) {
    NotificationKind.offer => Icons.local_offer_outlined,
    NotificationKind.weather => Icons.wb_sunny_outlined,
    NotificationKind.discovery => Icons.explore_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsViewModelProvider);
    final viewModel = ref.read(notificationsViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            icon: const Icon(Icons.done_all),
            onPressed: viewModel.markAllRead,
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: 'All clear',
              message: 'You have no notifications.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final n in notifications)
                Padding(
                  key: ValueKey(n.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey(n.id),
                    onDismissed: (_) => viewModel.remove(n.id),
                    child: ListTile(
                      tileColor: context.colors.surfaceContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      leading: Icon(
                        _icon(n.kind),
                        color: context.colors.primary,
                      ),
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight: n.read
                              ? FontWeight.w400
                              : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(n.body),
                      onTap: () => viewModel.markRead(n.id),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
