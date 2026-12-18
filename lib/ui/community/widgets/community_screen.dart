import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/new_post_sheet.dart';
import 'package:wayfern/ui/community/widgets/post_card.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/fade_in.dart';
import 'package:wayfern/ui/core/ui/load_more_footer.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(communityViewModelProvider);
    try {
      await ref.read(communityViewModelProvider.future);
    } on Exception {
      // The screen already shows what went wrong.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(communityViewModelProvider);
    final canPost = ref.watch(canPostProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: canPost
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(showPostSheet(context)),
              icon: const Icon(Icons.add),
              label: const Text('New post'),
            )
          : null,
      body: switch (feed) {
        AsyncValue(value: final page?) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // The bottom space keeps the last post clear of the button.
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              if (!canPost)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'Log in to post, like or comment.',
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                ),
              if (page.posts.isEmpty && page.next == null)
                const EmptyState(
                  icon: Icons.forum_outlined,
                  title: 'No posts yet',
                  message: 'Be the first to share a travel moment.',
                ),
              for (final post in page.posts)
                // As wide as a phone, also on a big screen.
                Center(
                  key: ValueKey(post.id),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: FadeIn(
                      child: Column(
                        children: [PostCard(post), const Divider(height: 1)],
                      ),
                    ),
                  ),
                ),
              if (page.next != null)
                LoadMoreFooter(
                  loading: page.loadingMore,
                  onLoadMore: ref
                      .read(communityViewModelProvider.notifier)
                      .loadMore,
                ),
            ],
          ),
        ),
        AsyncError() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load posts.'),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => ref.invalidate(communityViewModelProvider),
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
