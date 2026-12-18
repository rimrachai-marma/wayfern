import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/app_notification.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/notifications/view_models/notifications_viewmodel.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(NotificationKind kind) => switch (kind) {
    NotificationKind.offer => Icons.local_offer_outlined,
    NotificationKind.message => Icons.chat_bubble_outline,
    NotificationKind.comment => Icons.forum_outlined,
  };

  /// How long ago, in a few characters.
  static String _ago(DateTime date) {
    final age = DateTime.now().difference(date);
    if (age.inMinutes < 1) return 'now';
    if (age.inHours < 1) return '${age.inMinutes} min';
    if (age.inDays < 1) return '${age.inHours} h';
    if (age.inDays < 7) return '${age.inDays} d';
    return '${age.inDays ~/ 7} w';
  }

  /// Opens what the notification is about.
  void _open(BuildContext context, AppNotification n) {
    final partnerId = n.partnerId;
    switch (n.kind) {
      case NotificationKind.message when partnerId != null:
        context.push(Routes.thread(partnerId, n.partnerName ?? n.title));
      case NotificationKind.comment:
        context.push(Routes.community);
      case NotificationKind.message || NotificationKind.offer:
        break;
    }
  }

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
                      subtitle: Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        _ago(n.date),
                        style: TextStyle(
                          color: context.colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () {
                        viewModel.markRead(n.id);
                        _open(context, n);
                      },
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
