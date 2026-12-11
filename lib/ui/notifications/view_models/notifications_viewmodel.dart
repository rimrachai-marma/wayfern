import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/app_notification.dart';

final notificationsViewModelProvider =
    NotifierProvider.autoDispose<NotificationsViewModel, List<AppNotification>>(
      NotificationsViewModel.new,
    );

class NotificationsViewModel extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => ref.watch(notificationRepositoryProvider);

  NotificationRepository get _repository =>
      ref.read(notificationRepositoryProvider.notifier);

  void markRead(String id) => _repository.markRead(id);

  void markAllRead() => _repository.markAllRead();

  void remove(String id) => _repository.remove(id);
}
