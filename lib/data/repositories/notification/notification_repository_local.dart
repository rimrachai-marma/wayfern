import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/domain/models/app_notification.dart';

/// Sample notifications for demo mode, kept in memory.
class NotificationRepositoryLocal extends NotificationRepository {
  @override
  List<AppNotification> build() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'message',
        kind: NotificationKind.message,
        title: 'Daniel',
        body: 'Hi! Are you still thinking of visiting Kyoto in spring?',
        date: now.subtract(const Duration(minutes: 20)),
        partnerId: 'user-daniel',
        partnerName: 'Daniel',
      ),
      AppNotification(
        id: 'comment',
        kind: NotificationKind.comment,
        title: 'Priya commented on your post',
        body: 'Great photos! Which hotel was that?',
        date: now.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'offer',
        kind: NotificationKind.offer,
        title: 'Weekend offer',
        body: '10% off everywhere',
        date: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  @override
  void markRead(String id) {
    state = [for (final n in state) n.id == id ? n.copyWith(read: true) : n];
  }

  @override
  void markAllRead() {
    state = [for (final n in state) n.copyWith(read: true)];
  }

  @override
  void remove(String id) {
    state = state.where((n) => n.id != id).toList();
  }
}
