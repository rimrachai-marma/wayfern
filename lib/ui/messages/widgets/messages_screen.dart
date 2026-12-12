import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';

/// The inbox: one line for each person the user has talked to.
class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(messagesViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: !ref.watch(canPostProvider)
          ? const EmptyState(
              icon: Icons.lock_outline,
              title: 'Log in to see your messages',
              message: 'Private messages are for travelers with an account.',
            )
          : switch (messages) {
              AsyncValue(value: final list?) =>
                conversationsOf(list).isEmpty
                    ? const EmptyState(
                        icon: Icons.mail_outline,
                        title: 'No messages yet',
                        message:
                            'Tap the menu on a community post and choose '
                            'Message to start a conversation.',
                      )
                    : ListView(
                        children: [
                          for (final c in conversationsOf(list))
                            _ConversationTile(c),
                        ],
                      ),
              AsyncError() => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not open your messages.'),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () =>
                          ref.invalidate(messagesViewModelProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile(this.conversation);

  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = conversation.last;
    final unread = ref.watch(messageReadRepositoryProvider).isUnread(last);
    final emphasis = unread ? FontWeight.w700 : null;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: context.colors.primary,
        child: Text(
          conversation.partnerName.characters.first.toUpperCase(),
          style: TextStyle(color: context.colors.onPrimary),
        ),
      ),
      title: Text(
        conversation.partnerName,
        style: TextStyle(fontWeight: emphasis),
      ),
      subtitle: Text(
        last.isMine ? 'You: ${last.preview}' : last.preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontWeight: emphasis),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            MaterialLocalizations.of(context).formatShortDate(last.date),
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          if (unread)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                label: 'Unread',
                child: CircleAvatar(
                  radius: 5,
                  backgroundColor: context.colors.primary,
                ),
              ),
            ),
        ],
      ),
      onTap: () => context.push(
        Routes.thread(conversation.partnerId, conversation.partnerName),
      ),
    );
  }
}
