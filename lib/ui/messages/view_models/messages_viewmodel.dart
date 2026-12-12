import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// All of the user's private messages. The inbox and every conversation read
/// from this one live list. Closed when nobody watches, which also closes the
/// live connection.
final messagesViewModelProvider =
    StreamNotifierProvider.autoDispose<MessagesViewModel, List<DirectMessage>>(
      MessagesViewModel.new,
      retry: (_, _) => null,
    );

class MessagesViewModel extends StreamNotifier<List<DirectMessage>> {
  @override
  Stream<List<DirectMessage>> build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    if (!ref.watch(canPostProvider)) return Stream.value(const []);
    return ref.watch(directMessageRepositoryProvider).messages();
  }

  /// Returns false when the message could not be sent.
  Future<bool> send({
    required String partnerId,
    required String partnerName,
    required String text,
  }) async {
    final account = ref.read(authRepositoryProvider).account;
    final repository = ref.read(directMessageRepositoryProvider);
    try {
      await repository.send(
        partnerId: partnerId,
        partnerName: partnerName,
        author: account?.publicName ?? 'Guest traveler',
        text: text.trim(),
      );
      return true;
    } on Exception {
      return false;
    }
  }
}
