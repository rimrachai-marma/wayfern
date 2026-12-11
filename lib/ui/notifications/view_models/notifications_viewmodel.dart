import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/domain/models/app_notification.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class NotificationsViewModel extends ViewModel {
  NotificationsViewModel({
    required NotificationRepository notificationRepository,
  }) : _repository = notificationRepository,
       super([notificationRepository]);

  final NotificationRepository _repository;

  List<AppNotification> get notifications => _repository.notifications;

  void markRead(String id) => _repository.markRead(id);

  void markAllRead() => _repository.markAllRead();

  void remove(String id) => _repository.remove(id);
}
