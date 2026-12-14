import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// What a chat room shows: the live messages and the older ones loaded so far.
class ChatFeed {
  const ChatFeed(
    this.messages, {
    this.hasOlder = false,
    this.loadingOlder = false,
  });

  /// Newest first.
  final List<Message> messages;

  /// Whether there may be messages before the oldest one shown.
  final bool hasOlder;

  /// True while they are on their way.
  final bool loadingOlder;
}

/// One destination's chat room, by destination id. Closed when nobody watches,
/// which also closes the live connection.
final chatViewModelProvider = StreamNotifierProvider.autoDispose
    .family<ChatViewModel, ChatFeed, String>(
      ChatViewModel.new,
      retry: (_, _) => null,
    );

class ChatViewModel extends StreamNotifier<ChatFeed> {
  ChatViewModel(this.destinationId);

  final String destinationId;

  /// Every message seen since the room was opened, by id. The live batch only
  /// holds the newest ones, so without this a message would vanish from the
  /// screen as new ones pushed it out of the batch.
  final _known = <String, Message>{};

  /// Where the next older batch starts.
  MessageCursor? _older;
  var _loadedOlder = false;
  var _loadingOlder = false;

  /// Goes up when the room starts over, so a late answer is thrown away.
  var _generation = 0;

  @override
  Stream<ChatFeed> build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    _generation++;
    _known.clear();
    _older = null;
    _loadedOlder = false;
    _loadingOlder = false;
    if (!ref.watch(canPostProvider)) return Stream.value(const ChatFeed([]));
    return ref
        .watch(chatRepositoryProvider)
        .messages(destinationId)
        .map(_merge);
  }

  ChatFeed _merge(ChatPage live) {
    // After a long break in the connection the live batch can share nothing
    // with what is here. Start again rather than leave a hole in the middle.
    if (live.older != null &&
        _known.isNotEmpty &&
        !live.messages.any((m) => _known.containsKey(m.id))) {
      _known.clear();
      _older = null;
      _loadedOlder = false;
    }
    live.deletedIds.forEach(_known.remove);
    for (final message in live.messages) {
      _known[message.id] = message;
    }
    if (!_loadedOlder) _older ??= live.older;
    return _feed();
  }

  ChatFeed _feed() {
    final messages = _known.values.toList()
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return ChatFeed(
      messages,
      hasOlder: _older != null,
      loadingOlder: _loadingOlder,
    );
  }

  /// Adds the batch before the oldest message shown. Returns false when it
  /// could not be loaded.
  Future<bool> loadOlder() async {
    final before = _older;
    if (before == null || _loadingOlder) return true;
    final generation = _generation;
    _loadingOlder = true;
    state = AsyncData(_feed());
    ChatPage? page;
    try {
      page = await ref
          .read(chatRepositoryProvider)
          .olderMessages(destinationId, before);
    } on Exception {
      // The button stays, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    _loadingOlder = false;
    if (page != null) {
      for (final message in page.messages) {
        _known[message.id] = message;
      }
      _older = page.older;
      _loadedOlder = true;
    }
    state = AsyncData(_feed());
    return page != null;
  }

  /// Returns false when the message could not be sent.
  Future<bool> send(String text) {
    final account = ref.read(authRepositoryProvider).account;
    final repository = ref.read(chatRepositoryProvider);
    return _attempt(
      () => repository.send(
        destinationId,
        author: account?.publicName ?? 'Guest traveler',
        text: text.trim(),
      ),
    );
  }

  Future<bool> delete(Message message) async {
    final repository = ref.read(chatRepositoryProvider);
    final deleted = await _attempt(() => repository.delete(message));
    // An old message is not in the live batch, so nothing else would remove it.
    if (deleted && ref.mounted && _known.remove(message.id) != null) {
      state = AsyncData(_feed());
    }
    return deleted;
  }

  Future<bool> _attempt(Future<void> Function() change) async {
    try {
      await change();
      return true;
    } on Exception {
      return false;
    }
  }
}
