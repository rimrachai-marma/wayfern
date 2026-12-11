import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/domain/models/app_notification.dart';

/// Sample notifications, kept in memory.
class NotificationRepositoryLocal extends NotificationRepository {
  @override
  List<AppNotification> build() => const [
    AppNotification(
      id: 'offer',
      kind: NotificationKind.offer,
      title: 'Weekend offer',
      body: 'Use WAYFERN10 for 10% off your next stay.',
    ),
    AppNotification(
      id: 'weather',
      kind: NotificationKind.weather,
      title: 'Great weather in Phuket',
      body: 'The dry season is a good time to visit.',
    ),
    AppNotification(
      id: 'discovery',
      kind: NotificationKind.discovery,
      title: 'New places to explore',
      body: 'See what is popular in France right now.',
    ),
  ];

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
