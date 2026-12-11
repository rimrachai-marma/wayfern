import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/domain/models/app_notification.dart';

/// Sample notifications, kept in memory.
class NotificationRepositoryLocal extends NotificationRepository {
  List<AppNotification> _items = const [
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
  List<AppNotification> get notifications => List.unmodifiable(_items);

  @override
  void markRead(String id) {
    _items = [for (final n in _items) n.id == id ? n.copyWith(read: true) : n];
    notifyListeners();
  }

  @override
  void markAllRead() {
    _items = [for (final n in _items) n.copyWith(read: true)];
    notifyListeners();
  }

  @override
  void remove(String id) {
    _items = _items.where((n) => n.id != id).toList();
    notifyListeners();
  }
}
