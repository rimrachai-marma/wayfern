import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/live/view_models/live_viewmodel.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';

/// The inbox: one line for each person the user has talked to.
class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  Future<void> _loadOlder(BuildContext context, WidgetRef ref) async {
    final loaded = await ref
        .read(messagesViewModelProvider.notifier)
        .loadOlder();
    if (!loaded && context.mounted) {
      showMessage(context, 'Could not load older conversations.');
    }
  }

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
              AsyncValue(value: final inbox?) =>
                conversationsOf(inbox.messages).isEmpty && !inbox.hasOlder
                    ? const EmptyState(
                        icon: Icons.mail_outline,
                        title: 'No messages yet',
                        message:
                            'Tap the menu on a community post and choose '
                            'Message to start a conversation.',
                      )
                    : ListView(
                        children: [
                          for (final c in conversationsOf(inbox.messages))
                            _ConversationTile(c),
                          if (inbox.hasOlder)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: inbox.loadingOlder
                                    ? const CircularProgressIndicator()
                                    : OutlinedButton(
                                        onPressed: () =>
                                            unawaited(_loadOlder(context, ref)),
                                        child: const Text(
                                          'Load older conversations',
                                        ),
                                      ),
                              ),
                            ),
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
    final online = ref.watch(
      liveViewModelProvider(LiveTopics.online)
          .select((live) => live.online.contains(conversation.partnerId)),
    );
    return ListTile(
      // A green dot on the avatar while they have the app open.
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: context.colors.primary,
            child: Text(
              conversation.partnerName.characters.first.toUpperCase(),
              style: TextStyle(color: context.colors.onPrimary),
            ),
          ),
          if (online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                label: 'Online',
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E),
                    shape: BoxShape.circle,
                    // Sets the dot apart from the avatar.
                    border: Border.all(color: context.colors.surface, width: 2),
                  ),
                ),
              ),
            ),
        ],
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
