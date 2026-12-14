import 'dart:async';

import 'package:wayfern/data/repositories/chat/chat_repository.dart';
import 'package:wayfern/domain/models/message.dart';

/// Demo mode: a made-up greeting, and messages last until the app closes.
class ChatRepositoryLocal implements ChatRepository {
  final _rooms = <String, List<Message>>{};
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  List<Message> _room(String destinationId) => _rooms.putIfAbsent(
    destinationId,
    () => [
      Message(
        id: 'welcome-$destinationId',
        author: 'Maya',
        text: 'Hi! Ask me anything about this place.',
        date: DateTime(2026, 12, 10, 9, 30),
      ),
    ],
  );

  @override
  Stream<ChatPage> messages(String destinationId) => Stream.multi((out) {
    void emit() => out.add(_page(_room(destinationId), 0));
    emit();
    final subscription = _changes.stream.listen((_) => emit());
    out.onCancel = subscription.cancel;
  });

  @override
  Future<ChatPage> olderMessages(
    String destinationId,
    MessageCursor before,
  ) async {
    final room = _room(destinationId);
    final index = room.indexWhere((m) => m.id == before.id);
    return _page(room, index < 0 ? room.length : index + 1);
  }

  /// One batch of [room], which is kept newest first.
  ChatPage _page(List<Message> room, int start) {
    final page = room.skip(start).take(ChatRepository.pageSize).toList();
    return ChatPage(
      page,
      older: start + page.length < room.length
          ? (createdAt: page.last.date.toIso8601String(), id: page.last.id)
          : null,
    );
  }

  @override
  Future<void> send(
    String destinationId, {
    required String author,
    required String text,
  }) async {
    _room(destinationId).insert(
      0,
      Message(
        id: 'message${_nextId++}',
        author: author,
        text: text,
        date: DateTime.now(),
        isMine: true,
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> delete(Message message) async {
    for (final room in _rooms.values) {
      room.removeWhere((m) => m.id == message.id);
    }
    _changes.add(null);
  }
}
