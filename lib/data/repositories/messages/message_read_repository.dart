import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/direct_message.dart';

/// Remembers which private messages the user has read, on this phone.
abstract class MessageReadRepository extends Notifier<ReadMarks> {
  /// Marks the conversation with [partnerId] as read up to [upTo].
  Future<void> markRead(String partnerId, DateTime upTo);
}
