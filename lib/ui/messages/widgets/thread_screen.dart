import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/message_bubble.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';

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
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    final sent = await ref
        .read(messagesViewModelProvider.notifier)
        .send(
          partnerId: widget.partnerId,
          partnerName: widget.partnerName,
          text: text,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    // The text stays in the box if it did not go through.
    if (sent) {
      _text.clear();
    } else {
      showMessage(context, 'Could not send. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.partnerName)),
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
                      AsyncValue(value: final all?) => _list(
                        all.where((m) => m.partnerId == widget.partnerId),
                      ),
                      AsyncError() => const Center(
                        child: Text('Could not open this conversation.'),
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

  /// [thread] is newest first, like the list it came from.
  Widget _list(Iterable<DirectMessage> thread) {
    final messages = thread.toList();
    if (messages.isEmpty) {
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
      itemCount: messages.length,
      itemBuilder: (_, i) => MessageBubble(
        text: messages[i].text,
        date: messages[i].date,
        isMine: messages[i].isMine,
      ),
    );
  }
}
