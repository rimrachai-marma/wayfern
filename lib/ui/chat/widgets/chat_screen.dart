import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/ui/chat/view_models/chat_viewmodel.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/message_bubble.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/live/view_models/live_viewmodel.dart';
import 'package:wayfern/ui/live/widgets/live_title.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.destination, super.key});

  final Destination destination;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  bool _sending = false;

  ChatViewModel get _viewModel =>
      ref.read(chatViewModelProvider(widget.destination.id).notifier);

  void _typing(String text) => ref
      .read(
        liveViewModelProvider(LiveTopics.room(widget.destination.id)).notifier,
      )
      .setTyping(text.trim().isNotEmpty);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    _typing('');
    final sent = await _viewModel.send(text);
    if (!mounted) return;
    setState(() => _sending = false);
    // The text stays in the box if it did not go through.
    if (sent) {
      _text.clear();
    } else {
      showMessage(context, 'Could not send. Check your internet.');
    }
  }

  Future<void> _delete(Message message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await _viewModel.delete(message);
    if (!deleted && mounted) {
      showMessage(context, 'Could not delete. Check your internet.');
    }
  }

  Future<void> _loadOlder() async {
    final loaded = await _viewModel.loadOlder();
    if (!loaded && mounted) {
      showMessage(context, 'Could not load older messages.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = chatViewModelProvider(widget.destination.id);
    final feed = ref.watch(provider);
    final canPost = ref.watch(canPostProvider);
    final room = ref.watch(
      liveViewModelProvider(LiveTopics.room(widget.destination.id)),
    );
    return Scaffold(
      appBar: AppBar(
        title: LiveTitle(
          '${widget.destination.name} chat',
          status: room.online.isEmpty ? null : '${room.online.length} online',
        ),
      ),
      body: !canPost
          ? const EmptyState(
              icon: Icons.lock_outline,
              title: 'Log in to join the chat',
              message: 'Chat is for travelers with an account.',
            )
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: switch (feed) {
                      AsyncValue(value: final chat?)
                          when chat.messages.isEmpty && !chat.hasOlder =>
                        const EmptyState(
                          icon: Icons.chat_bubble_outline,
                          title: 'No messages yet',
                          message: 'Say hello or ask a question.',
                        ),
                      AsyncValue(value: final chat?) => ListView.builder(
                        // Starts at the bottom, like other chat apps.
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        // One more place, at the top, for the button.
                        itemCount:
                            chat.messages.length + (chat.hasOlder ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == chat.messages.length) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: chat.loadingOlder
                                    ? const CircularProgressIndicator()
                                    : OutlinedButton(
                                        onPressed: () =>
                                            unawaited(_loadOlder()),
                                        child: const Text(
                                          'Load older messages',
                                        ),
                                      ),
                              ),
                            );
                          }
                          final message = chat.messages[i];
                          return MessageBubble.of(
                            message,
                            onDelete: message.isMine
                                ? () => _delete(message)
                                : null,
                          );
                        },
                      ),
                      AsyncError() => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Could not open the chat.'),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () => ref.invalidate(provider),
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      ),
                      _ => const Center(child: CircularProgressIndicator()),
                    },
                  ),
                  if (room.typing.isNotEmpty)
                    TypingLine(room.typing.values.toList()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
                    child: Row(
                      children: [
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
}
