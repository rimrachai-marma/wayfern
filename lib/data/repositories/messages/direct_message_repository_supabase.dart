import 'dart:async';

import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/direct_message.dart';

class DirectMessageRepositorySupabase implements DirectMessageRepository {
  DirectMessageRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Stream<List<DirectMessage>> messages() {
    final myId = _supabase.currentUser?.id;
    return _supabase.watchDirectMessages().map(
      (rows) => [
        for (final row in rows)
          () {
            // The same row is "sent" for one person and "received" for the
            // other, so the partner is whichever side is not me.
            final mine = row['sender_id'] == myId;
            return DirectMessage(
              id: row['id'] as String,
              partnerId:
                  (mine ? row['recipient_id'] : row['sender_id']) as String,
              partnerName:
                  (mine ? row['recipient_name'] : row['sender_name']) as String,
              text: row['body'] as String,
              date: DateTime.parse(row['created_at'] as String).toLocal(),
              isMine: mine,
            );
          }(),
      ],
    );
  }

  @override
  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
  }) async {
    final id = await _supabase.insertDirectMessage({
      'recipient_id': partnerId,
      'sender_name': author,
      'recipient_name': partnerName,
      'body': text,
    });
    // Not awaited: the message is already sent, so the alert can follow.
    unawaited(_supabase.sendPush(id));
  }
}
