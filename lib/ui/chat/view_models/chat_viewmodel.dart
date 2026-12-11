import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// One destination's chat room, by destination id. Closed when nobody watches,
/// which also closes the live connection.
final chatViewModelProvider = StreamNotifierProvider.autoDispose
    .family<ChatViewModel, List<Message>, String>(
      ChatViewModel.new,
      retry: (_, _) => null,
    );

class ChatViewModel extends StreamNotifier<List<Message>> {
  ChatViewModel(this.destinationId);

  final String destinationId;

  @override
  Stream<List<Message>> build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    if (!ref.watch(canPostProvider)) return Stream.value(const []);
    return ref.watch(chatRepositoryProvider).messages(destinationId);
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

  Future<bool> delete(Message message) {
    final repository = ref.read(chatRepositoryProvider);
    return _attempt(() => repository.delete(message));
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
