import 'package:wayfern/data/repositories/chat/chat_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/message.dart';

class ChatRepositorySupabase implements ChatRepository {
  ChatRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Stream<List<Message>> messages(String destinationId) {
    final myId = _supabase.currentUser?.id;
    return _supabase
        .watchMessages(destinationId)
        .map(
          (rows) => [
            for (final row in rows)
              if (row['deleted'] != true)
                Message(
                  id: row['id'] as String,
                  author: row['author'] as String,
                  text: row['body'] as String,
                  date: DateTime.parse(row['created_at'] as String).toLocal(),
                  isMine: row['user_id'] == myId,
                ),
          ],
        );
  }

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
