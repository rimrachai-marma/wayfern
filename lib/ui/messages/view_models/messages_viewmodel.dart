import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// A fresh address for one message photo. Photos are private, so the address
/// is short-lived; it is asked for again whenever the photo is shown anew.
final messagePhotoUrlProvider = FutureProvider.autoDispose
    .family<String, String>(
      (ref, path) => ref.watch(directMessageRepositoryProvider).photoUrl(path),
    );

/// All of the user's private messages. The inbox and every conversation read
/// from this one live list. Closed when nobody watches, which also closes the
/// live connection.
final messagesViewModelProvider =
    StreamNotifierProvider.autoDispose<MessagesViewModel, Inbox>(
      MessagesViewModel.new,
      retry: (_, _) => null,
    );

/// How many messages from other people the user has not read yet. Watching it
/// keeps the live message list open, so use it only on screens that are shown.
final unreadMessageCountProvider = Provider.autoDispose<int>((ref) {
  final marks = ref.watch(messageReadRepositoryProvider);
  final inbox = ref.watch(messagesViewModelProvider).value;
  return inbox?.messages.where(marks.isUnread).length ?? 0;
});

class MessagesViewModel extends StreamNotifier<Inbox> {
  /// Every message seen since the list was opened, by id. The live batch only
  /// holds the newest ones, so without this a message would vanish from the
  /// screen as new ones pushed it out of the batch.
  final _known = <String, DirectMessage>{};

  /// Where the live batch ends: everything newer than this is here.
  MessageCursor? _boundary;

  /// Where the next batch of older conversations starts, once one was loaded.
  MessageCursor? _inboxOlder;
  var _inboxComplete = false;

  /// Where the next older batch of each opened conversation starts. Null once
  /// it has been loaded back to its start.
  final _threadOlder = <String, MessageCursor?>{};
  var _loadingOlder = false;

  /// Goes up when the list starts over, so a late answer is thrown away.
  var _generation = 0;

  @override
  Stream<Inbox> build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    _generation++;
    _forget();
    _loadingOlder = false;
    if (!ref.watch(canPostProvider)) return Stream.value(const Inbox([]));
    return ref.watch(directMessageRepositoryProvider).messages().map(_merge);
  }

  void _forget() {
    _known.clear();
    _boundary = null;
    _inboxOlder = null;
    _inboxComplete = false;
    _threadOlder.clear();
  }

  Inbox _merge(DirectMessagePage live) {
    // After a long break in the connection the live batch can share nothing
    // with what is here. Start again rather than leave a hole in the middle.
    if (live.older != null &&
        _known.isNotEmpty &&
        !live.messages.any((m) => _known.containsKey(m.id))) {
      _forget();
    }
    for (final message in live.messages) {
      _known[message.id] = message;
    }
    _boundary ??= live.older;
    return _inbox();
  }

  Inbox _inbox() {
    final messages = _known.values.toList()
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return Inbox(
      messages,
      hasOlder: !_inboxComplete && _boundary != null,
      loadingOlder: _loadingOlder,
      threadsHaveOlder: _boundary != null,
      completeThreads: {
        for (final entry in _threadOlder.entries)
          if (entry.value == null) entry.key,
      },
    );
  }

  /// Adds an older batch: of the conversation with [partnerId], or of all
  /// conversations when it is null. Returns false when it could not be loaded.
  Future<bool> loadOlder({String? partnerId}) async {
    final before = partnerId == null
        ? (_inboxComplete ? null : _inboxOlder ?? _boundary)
        : (_threadOlder.containsKey(partnerId)
              ? _threadOlder[partnerId]
              : _boundary);
    if (before == null || _loadingOlder) return true;
    final generation = _generation;
    _loadingOlder = true;
    state = AsyncData(_inbox());
    DirectMessagePage? page;
    try {
      page = await ref
          .read(directMessageRepositoryProvider)
          .olderMessages(before, partnerId: partnerId);
    } on Exception {
      // The button stays, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    _loadingOlder = false;
    if (page != null) {
      for (final message in page.messages) {
        _known[message.id] = message;
      }
      if (partnerId == null) {
        _inboxOlder = page.older;
        _inboxComplete = page.older == null;
      } else {
        _threadOlder[partnerId] = page.older;
      }
    }
    state = AsyncData(_inbox());
    return page != null;
  }

  /// Marks everything from [partnerId] that has arrived so far as read. Call
  /// it while their conversation is on screen.
  Future<void> markRead(String partnerId) async {
    final newest = (state.value?.messages ?? const <DirectMessage>[])
        .where((m) => m.partnerId == partnerId && !m.isMine)
        .map((m) => m.date)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    if (newest == null) return;
    await ref
        .read(messageReadRepositoryProvider.notifier)
        .markRead(partnerId, newest);
  }

  /// Lets the sender know their messages were seen. Call it only while the
  /// conversation is in front of the user.
  Future<void> markSeen(String partnerId) async {
    final unseen = (state.value?.messages ?? const <DirectMessage>[]).any(
      (m) => m.partnerId == partnerId && !m.isMine && !m.isSeen,
    );
    if (!unseen) return;
    try {
      await ref.read(directMessageRepositoryProvider).markSeen(partnerId);
    } on Exception catch (error) {
      debugPrint('Could not mark messages seen: $error');
    }
  }

  /// Lets the user choose a photo. Null if they back out.
  Future<PickedPhoto?> pickPhoto() =>
      ref.read(photoPickerServiceProvider).pick();

  /// Returns false when the message could not be sent. It needs some text, a
  /// photo, or both.
  Future<bool> send({
    required String partnerId,
    required String partnerName,
    required String text,
    PickedPhoto? photo,
  }) async {
    final account = ref.read(authRepositoryProvider).account;
    final repository = ref.read(directMessageRepositoryProvider);
    try {
      await repository.send(
        partnerId: partnerId,
        partnerName: partnerName,
        author: account?.publicName ?? 'Guest traveler',
        text: text.trim(),
        photo: photo,
      );
      return true;
    } on Exception {
      return false;
    }
  }
}
