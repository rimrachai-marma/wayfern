import 'package:wayfern/data/repositories/chat/chat_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/message.dart';

class ChatRepositorySupabase implements ChatRepository {
  ChatRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Stream<ChatPage> messages(String destinationId) {
    final myId = _supabase.currentUser?.id;
    return _supabase
        .watchMessages(destinationId, limit: ChatRepository.pageSize)
        .map(
          (rows) => ChatPage(
            [
              for (final row in rows)
                if (row['deleted'] != true) _message(row, myId),
            ],
            deletedIds: {
              for (final row in rows)
                if (row['deleted'] == true) row['id'] as String,
            },
            // A full batch means there may be more before it.
            older: rows.length >= ChatRepository.pageSize
                ? _cursor(rows.last)
                : null,
          ),
        );
  }

  @override
  Future<ChatPage> olderMessages(
    String destinationId,
    MessageCursor before,
  ) async {
    // One extra row shows whether there is anything older still.
    final found = await _supabase.fetchOlderMessages(
      destinationId,
      before: before,
      limit: ChatRepository.pageSize + 1,
    );
    final rows = found.take(ChatRepository.pageSize).toList();
    final myId = _supabase.currentUser?.id;
    return ChatPage(
      [for (final row in rows) _message(row, myId)],
      older: found.length > ChatRepository.pageSize ? _cursor(rows.last) : null,
    );
  }

  MessageCursor _cursor(Map<String, dynamic> row) =>
      (createdAt: row['created_at'] as String, id: row['id'] as String);

  Message _message(Map<String, dynamic> row, String? myId) => Message(
    id: row['id'] as String,
    author: row['author'] as String,
    text: row['body'] as String,
    date: DateTime.parse(row['created_at'] as String).toLocal(),
    isMine: row['user_id'] == myId,
  );

  @override
  Future<void> send(
    String destinationId, {
    required String author,
    required String text,
  }) => _supabase.insertMessage({
    'destination_id': destinationId,
    'author': author,
    'body': text,
  });

  @override
  Future<void> delete(Message message) => _supabase.deleteMessage(message.id);
}
