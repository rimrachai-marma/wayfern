import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/message_bubble.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/live/view_models/live_viewmodel.dart';
import 'package:wayfern/ui/live/widgets/live_title.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';
import 'package:wayfern/ui/messages/widgets/message_photo.dart';

/// A private conversation with one person.
class ThreadScreen extends ConsumerStatefulWidget {
  const ThreadScreen({
    required this.partnerId,
    required this.partnerName,
    super.key,
  });

  final String partnerId;
  final String partnerName;

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  /// The storage bucket refuses anything bigger.
  static const _maxPhotoBytes = 5 * 1024 * 1024;

  final _text = TextEditingController();
  PickedPhoto? _photo;
  bool _sending = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back to the app counts as seeing what arrived meanwhile.
    _lifecycle = AppLifecycleListener(onShow: () => unawaited(_markRead()));
    // Whatever is already here counts as read once the conversation is open,
    // and so does anything that arrives while it stays open.
    ref.listenManual(
      messagesViewModelProvider,
      (_, _) => unawaited(_markRead()),
      fireImmediately: true,
    );
  }

  void _typing(String text) => ref
      .read(
        liveViewModelProvider(ref.read(directTopicProvider(widget.partnerId)))
            .notifier,
      )
      .setTyping(text.trim().isNotEmpty);

  /// Does nothing while the app is out of sight, so nobody is told their
  /// message was seen when it wasn't.
  Future<void> _markRead() async {
    final outOfSight = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden || AppLifecycleState.paused => true,
      _ => false,
    };
    if (outOfSight) return;
    final viewModel = ref.read(messagesViewModelProvider.notifier);
    await Future.wait([
      viewModel.markRead(widget.partnerId),
      viewModel.markSeen(widget.partnerId),
    ]);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await ref
          .read(messagesViewModelProvider.notifier)
          .pickPhoto();
      if (photo == null || !mounted) return;
      if (photo.bytes.length > _maxPhotoBytes) {
        showMessage(context, 'That photo is over 5 MB. Choose another.');
        return;
      }
      setState(() => _photo = photo);
    } on Exception {
      if (mounted) showMessage(context, 'Could not open that photo.');
    }
  }

  Future<void> _send() async {
    final text = _text.text;
    final photo = _photo;
    if ((text.trim().isEmpty && photo == null) || _sending) return;
    setState(() => _sending = true);
    _typing('');
    final sent = await ref
        .read(messagesViewModelProvider.notifier)
        .send(
          partnerId: widget.partnerId,
          partnerName: widget.partnerName,
          text: text,
          photo: photo,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    // The text and photo stay if they did not go through.
    if (sent) {
      _text.clear();
      setState(() => _photo = null);
    } else {
      showMessage(context, 'Could not send. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesViewModelProvider);
    final typing = ref
        .watch(
          liveViewModelProvider(
            ref.watch(directTopicProvider(widget.partnerId)),
          ),
        )
        .typing
        .containsKey(widget.partnerId);
    final online = ref
        .watch(liveViewModelProvider(LiveTopics.online))
        .online
        .contains(widget.partnerId);
    return Scaffold(
      appBar: AppBar(
        title: LiveTitle(
          widget.partnerName,
          status: !ref.watch(canPostProvider)
              ? null
              : typing
              ? 'typing…'
              : online
              ? 'Online'
              : 'Offline',
        ),
      ),
      body: !ref.watch(canPostProvider)
          ? const EmptyState(
              icon: Icons.lock_outline,
              title: 'Log in to send messages',
              message: 'Private messages are for travelers with an account.',
            )
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: switch (messages) {
                      AsyncValue(value: final inbox?) => _list(inbox),
                      AsyncError() => const Center(
                        child: Text('Could not open this conversation.'),
                      ),
                      _ => const Center(child: CircularProgressIndicator()),
                    },
                  ),
                  if (_photo != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _photo!.bytes,
                              height: 72,
                              width: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: _sending
                                ? null
                                : () => setState(() => _photo = null),
                            icon: const Icon(Icons.close),
                            label: const Text('Remove'),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Add a photo',
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          onPressed: _sending ? null : _pickPhoto,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _text,
                            onChanged: _typing,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: 'Message',
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Send',
                          icon: const Icon(Icons.send),
                          onPressed: _sending ? null : _send,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _loadOlder() async {
    final loaded = await ref
        .read(messagesViewModelProvider.notifier)
        .loadOlder(partnerId: widget.partnerId);
    if (!loaded && mounted) {
      showMessage(context, 'Could not load older messages.');
    }
  }

  Widget _list(Inbox inbox) {
    // Newest first, like the list they come from.
    final messages = inbox.messages
        .where((m) => m.partnerId == widget.partnerId)
        .toList();
    final hasOlder = inbox.hasOlderWith(widget.partnerId);
    if (messages.isEmpty && !hasOlder) {
      return EmptyState(
        icon: Icons.chat_bubble_outline,
        title: 'Say hello to ${widget.partnerName}',
        message: 'Only the two of you can read this conversation.',
      );
    }
    return ListView.builder(
      // Starts at the bottom, like other chat apps.
      reverse: true,
      padding: const EdgeInsets.all(16),
      // One more place, at the top, for the button.
      itemCount: messages.length + (hasOlder ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == messages.length) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: inbox.loadingOlder
                  ? const CircularProgressIndicator()
                  : OutlinedButton(
                      onPressed: () => unawaited(_loadOlder()),
                      child: const Text('Load older messages'),
                    ),
            ),
          );
        }
        final message = messages[i];
        return MessageBubble(
          text: message.text,
          date: message.date,
          isMine: message.isMine,
          delivered: message.isMine ? message.isDelivered : null,
          seen: message.isSeen,
          attachment: message.hasPhoto ? MessagePhoto(message) : null,
        );
      },
    );
  }
}
