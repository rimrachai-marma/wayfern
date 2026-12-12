import 'dart:async';

import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/domain/models/direct_message.dart';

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
      ),
    );
    _changes.add(null);
  }
}
