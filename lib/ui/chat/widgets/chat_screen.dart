import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/ui/chat/view_models/chat_viewmodel.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';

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

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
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

  @override
  Widget build(BuildContext context) {
    final provider = chatViewModelProvider(widget.destination.id);
    final messages = ref.watch(provider);
    final canPost = ref.watch(canPostProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.destination.name} chat')),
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
                    child: switch (messages) {
                      AsyncValue(value: final list?) when list.isEmpty =>
                        const EmptyState(
                          icon: Icons.chat_bubble_outline,
                          title: 'No messages yet',
                          message: 'Say hello or ask a question.',
                        ),
                      AsyncValue(value: final list?) => ListView.builder(
                        // Starts at the bottom, like other chat apps.
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        itemBuilder: (_, i) => _Bubble(
                          list[i],
                          onDelete: list[i].isMine
                              ? () => _delete(list[i])
                              : null,
                        ),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _text,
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

class _Bubble extends StatelessWidget {
  const _Bubble(this.message, {required this.onDelete});

  final Message message;

  /// Null for other people's messages.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final color = mine ? context.colors.onPrimary : context.colors.onSurface;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(message.date));
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Material(
            color: mine
                ? context.colors.primary
                : context.colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onLongPress: onDelete,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!mine)
                      Text(
                        message.author,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: context.colors.primary,
                        ),
                      ),
                    Text(message.text, style: TextStyle(color: color)),
                    const SizedBox(height: 2),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 11,
                        color: color.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
