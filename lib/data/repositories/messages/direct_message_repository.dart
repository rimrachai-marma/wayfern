import 'package:wayfern/domain/models/direct_message.dart';

/// Private messages between two people.
abstract class DirectMessageRepository {
  /// Every message the user sent or received, newest first. Sends a new list
  /// after every change, so open screens update by themselves.
  Stream<List<DirectMessage>> messages();

  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
  });
}
