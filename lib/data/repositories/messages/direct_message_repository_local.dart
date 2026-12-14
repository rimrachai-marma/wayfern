import 'dart:async';

import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/post.dart';

/// Demo mode: one made-up greeting, and messages last until the app closes.
class DirectMessageRepositoryLocal implements DirectMessageRepository {
  final _messages = <DirectMessage>[
    DirectMessage(
      id: 'welcome',
      partnerId: 'user-daniel',
      partnerName: 'Daniel',
      text: 'Hi! Welcome to Wayfern.',
      date: DateTime(2026, 12, 10, 9, 30),
    ),
  ];
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  @override
  Stream<List<DirectMessage>> messages() => Stream.multi((out) {
    void emit() => out.add(List.unmodifiable(_messages));
    emit();
    final subscription = _changes.stream.listen((_) => emit());
    out.onCancel = subscription.cancel;
  });

  @override
  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
    PickedPhoto? photo,
  }) async {
    _messages.insert(
      0,
      DirectMessage(
        id: 'message${_nextId++}',
        partnerId: partnerId,
        partnerName: partnerName,
        text: text,
        date: DateTime.now(),
        isMine: true,
        imageBytes: photo?.bytes,
      ),
    );
    _changes.add(null);
  }

  /// Demo mode has no other phone to tell.
  @override
  Future<void> markDelivered() async {}

  @override
  Future<void> markSeen(String partnerId) async {}

  /// Demo photos are shown from memory and never need an address.
  @override
  Future<String> photoUrl(String imagePath) =>
      Future.error(UnsupportedError('Demo photos have no address'));
}
