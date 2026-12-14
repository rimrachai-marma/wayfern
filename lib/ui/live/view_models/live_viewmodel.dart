import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/live/live_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

/// Who is online and typing on one [LiveTopics] topic. The connection stays
/// open only while something watches this.
final liveViewModelProvider = NotifierProvider.autoDispose
    .family<LiveViewModel, LiveState, String>(LiveViewModel.new);

/// The name of the private conversation with someone.
final directTopicProvider = Provider.autoDispose.family<String, String>((
  ref,
  partnerId,
) {
  ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
  return LiveTopics.direct(ref.watch(liveRepositoryProvider).myId, partnerId);
});

/// Tells the server which private messages reached this phone, so their
/// senders see them as delivered. Watched while the app is open.
final deliveryProvider = Provider.autoDispose<void>((ref) {
  ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
  if (!ref.watch(canPostProvider)) return;
  final repository = ref.watch(directMessageRepositoryProvider);
  final subscription = repository.messages().listen(
    (page) {
      if (page.messages.every((m) => m.isMine || m.isDelivered)) return;
      unawaited(
        repository.markDelivered().catchError((Object error) {
          debugPrint('Could not mark messages delivered: $error');
        }),
      );
    },
    // The chat screens report connection problems.
    onError: (Object error) => debugPrint('Delivery watch: $error'),
  );
  ref.onDispose(subscription.cancel);
});

class LiveViewModel extends Notifier<LiveState> {
  LiveViewModel(this.topic);

  final String topic;
  LiveRoom? _room;

  @override
  LiveState build() {
    // Starts over after logging in or out.
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    _room = null;
    if (!ref.watch(canPostProvider)) return const LiveState();
    final room = ref.watch(liveRepositoryProvider).join(topic);
    final subscription = room.states.listen((value) => state = value);
    ref.onDispose(() {
      unawaited(subscription.cancel());
      unawaited(room.close());
    });
    _room = room;
    return const LiveState();
  }

  void setOnline(bool online) => _room?.setOnline(online);

  void setTyping(bool typing) {
    final account = ref.read(authRepositoryProvider).account;
    _room?.setTyping(typing, name: account?.publicName ?? 'Guest traveler');
  }
}
