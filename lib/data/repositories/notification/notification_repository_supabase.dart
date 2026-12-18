import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/app_notification.dart';

/// The signed-in user's notifications, from the database. The database adds
/// them (see supabase/push.sql) and they reach an open app straight away.
/// Someone who is not signed in has none.
class NotificationRepositorySupabase extends NotificationRepository {
  /// The most recent ones kept on screen.
  static const _limit = 50;

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;

  @override
  List<AppNotification> build() {
    // Runs again whenever someone logs in or out.
    final owner = ref.watch(
      authRepositoryProvider.select((auth) => auth.account?.email),
    );
    if (owner == null) return const [];
    final subscription = _supabase
        .watchNotifications(limit: _limit)
        .listen(
          (rows) => state = [for (final row in rows) _notification(row)],
          // Offline: what is shown stays.
          onError: (Object error) =>
              debugPrint('Could not load notifications: $error'),
        );
    ref.onDispose(subscription.cancel);
    return const [];
  }

  @override
  void markRead(String id) {
    state = [for (final n in state) n.id == id ? n.copyWith(read: true) : n];
    _send(_supabase.markNotificationRead(id));
  }

  @override
  void markAllRead() {
    state = [for (final n in state) n.copyWith(read: true)];
    _send(_supabase.markAllNotificationsRead());
  }

  @override
  void remove(String id) {
    state = state.where((n) => n.id != id).toList();
    _send(_supabase.deleteNotification(id));
  }

  /// The list is already changed on screen. If sending fails, the database
  /// still has the old state, and it comes back the next time the list loads.
  void _send(Future<void> change) {
    unawaited(
      change.catchError(
        (Object error) => debugPrint('Could not save the change: $error'),
      ),
    );
  }

  AppNotification _notification(Map<String, dynamic> row) {
    final data = (row['data'] as Map<String, dynamic>?) ?? const {};
    return AppNotification(
      id: row['id'] as String,
      kind: switch (row['kind']) {
        'message' => NotificationKind.message,
        'comment' => NotificationKind.comment,
        _ => NotificationKind.offer,
      },
      title: row['title'] as String,
      body: row['body'] as String? ?? '',
      date: DateTime.parse(row['created_at'] as String).toLocal(),
      read: row['is_read'] as bool? ?? false,
      partnerId: data['partner_id'] as String?,
      partnerName: data['partner_name'] as String?,
      postId: data['post_id'] as String?,
    );
  }
}
