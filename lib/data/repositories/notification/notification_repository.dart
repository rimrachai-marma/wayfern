import 'package:flutter/foundation.dart';
import 'package:wayfern/domain/models/app_notification.dart';

abstract class NotificationRepository extends ChangeNotifier {
  List<AppNotification> get notifications;

  void markRead(String id);

  void markAllRead();

  void remove(String id);
}
