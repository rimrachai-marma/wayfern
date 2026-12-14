import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';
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
    StreamNotifierProvider.autoDispose<MessagesViewModel, List<DirectMessage>>(
      MessagesViewModel.new,
      retry: (_, _) => null,
    );

/// How many messages from other people the user has not read yet. Watching it
/// keeps the live message list open, so use it only on screens that are shown.
final unreadMessageCountProvider = Provider.autoDispose<int>((ref) {
  final marks = ref.watch(messageReadRepositoryProvider);
  final messages = ref.watch(messagesViewModelProvider).value ?? const [];
  return messages.where(marks.isUnread).length;
});

class MessagesViewModel extends StreamNotifier<List<DirectMessage>> {
  @override
  Stream<List<DirectMessage>> build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    if (!ref.watch(canPostProvider)) return Stream.value(const []);
    return ref.watch(directMessageRepositoryProvider).messages();
  }

  /// Marks everything from [partnerId] that has arrived so far as read. Call
  /// it while their conversation is on screen.
  Future<void> markRead(String partnerId) async {
    final newest = (state.value ?? const <DirectMessage>[])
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
    final unseen = (state.value ?? const <DirectMessage>[]).any(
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
