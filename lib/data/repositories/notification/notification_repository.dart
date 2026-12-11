import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/app_notification.dart';

abstract class NotificationRepository extends Notifier<List<AppNotification>> {
  void markRead(String id);

  void markAllRead();

  void remove(String id);
}
