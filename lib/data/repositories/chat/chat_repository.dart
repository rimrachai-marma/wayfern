import 'package:wayfern/domain/models/message.dart';

/// The chat rooms, one per destination.
abstract class ChatRepository {
  /// The room's messages, newest first. Sends a new list after every change.
  ///
  /// A Future gives one answer; a Stream keeps giving them, which is what makes
  /// the chat live.
  Stream<List<Message>> messages(String destinationId);

  Future<void> send(
    String destinationId, {
    required String author,
    required String text,
  });

  Future<void> delete(Message message);
}
