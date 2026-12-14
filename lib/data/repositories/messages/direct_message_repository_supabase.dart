import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/domain/models/post.dart';

class DirectMessageRepositorySupabase implements DirectMessageRepository {
  DirectMessageRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Stream<DirectMessagePage> messages() {
    final myId = _supabase.currentUser?.id;
    return _supabase
        .watchDirectMessages(limit: DirectMessageRepository.pageSize)
        .map(
          (rows) => DirectMessagePage(
            [for (final row in rows) _message(row, myId)],
            // A full batch means there may be more before it.
            older: rows.length >= DirectMessageRepository.pageSize
                ? _cursor(rows.last)
                : null,
          ),
        );
  }

  @override
  Future<DirectMessagePage> olderMessages(
    MessageCursor before, {
    String? partnerId,
  }) async {
    // One extra row shows whether there is anything older still.
    final found = await _supabase.fetchOlderDirectMessages(
      before: before,
      partnerId: partnerId,
      limit: DirectMessageRepository.pageSize + 1,
    );
    final rows = found.take(DirectMessageRepository.pageSize).toList();
    final myId = _supabase.currentUser?.id;
    return DirectMessagePage(
      [for (final row in rows) _message(row, myId)],
      older: found.length > DirectMessageRepository.pageSize
          ? _cursor(rows.last)
          : null,
    );
  }

  MessageCursor _cursor(Map<String, dynamic> row) =>
      (createdAt: row['created_at'] as String, id: row['id'] as String);

  DirectMessage _message(Map<String, dynamic> row, String? myId) {
    // The same row is "sent" for one person and "received" for the other, so
    // the partner is whichever side is not me.
    final mine = row['sender_id'] == myId;
    return DirectMessage(
      id: row['id'] as String,
      partnerId: (mine ? row['recipient_id'] : row['sender_id']) as String,
      partnerName:
          (mine ? row['recipient_name'] : row['sender_name']) as String,
      text: row['body'] as String,
      date: DateTime.parse(row['created_at'] as String).toLocal(),
      isMine: mine,
      isDelivered: row['delivered_at'] != null,
      isSeen: row['read_at'] != null,
      imagePath: row['image_path'] as String?,
    );
  }

  @override
  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
    PickedPhoto? photo,
  }) async {
    // The photo goes to storage first; the message only keeps its path.
    final path = photo == null
        ? null
        : await _supabase.uploadMessagePhoto(photo);
    final String id;
    try {
      id = await _supabase.insertDirectMessage({
        'recipient_id': partnerId,
        'sender_name': author,
        'recipient_name': partnerName,
        'body': text,
        'image_path': path,
      });
    } on Exception {
      // No message points at the photo, so do not leave it behind.
      if (path != null) await _removePhoto(path);
      rethrow;
    }
    // Not awaited: the message is already sent, so the alert can follow.
    unawaited(_supabase.sendPush(id));
  }

  @override
  Future<void> markDelivered() => _supabase.markMessagesDelivered();

  @override
  Future<void> markSeen(String partnerId) =>
      _supabase.markMessagesSeen(partnerId);

  @override
  Future<String> photoUrl(String imagePath) =>
      _supabase.messagePhotoUrl(imagePath);

  Future<void> _removePhoto(String path) async {
    try {
      await _supabase.deleteMessagePhoto(path);
    } on Exception catch (error) {
      // A leftover file is harmless, so this does not count as a failure.
      debugPrint('Could not delete photo: $error');
    }
  }
}
