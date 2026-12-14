import 'package:wayfern/domain/models/message.dart';

/// The chat rooms, one per destination.
abstract class ChatRepository {
  /// How many messages are loaded at a time.
  static const pageSize = 50;

  /// The room's newest messages, sent again after every change.
  ///
  /// A Future gives one answer; a Stream keeps giving them, which is what makes
  /// the chat live.
  Stream<ChatPage> messages(String destinationId);

  /// The batch of messages just older than [before].
  Future<ChatPage> olderMessages(String destinationId, MessageCursor before);

  Future<void> send(
    String destinationId, {
    required String author,
    required String text,
  });

  Future<void> delete(Message message);
}
