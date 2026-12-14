import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/comments_sheet.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/photo_carousel.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';

class PostCard extends ConsumerWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  Future<void> _like(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(communityViewModelProvider.notifier)
        .toggleLike(post);
    if (!saved && context.mounted) {
      showMessage(context, 'Could not save. Check your internet.');
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(communityViewModelProvider.notifier);
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _EditPostDialog(post.text),
    );
    if (text == null) return;
    final saved = await viewModel.editText(post, text);
    if (!saved && context.mounted) {
      showMessage(context, 'Could not save. Check your internet.');
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(communityViewModelProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this post?'),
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
    if (confirmed != true) return;
    final deleted = await viewModel.delete(post);
    if (!deleted && context.mounted) {
      showMessage(context, 'Could not delete. Check your internet.');
    }
  }

  static const _reasons = {
    'spam': 'Spam',
    'inappropriate': 'Inappropriate or offensive',
    'other': 'Something else',
  };

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(communityViewModelProvider.notifier);
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Why are you reporting this?'),
        children: [
          for (final MapEntry(:key, :value) in _reasons.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, key),
              child: Text(value),
            ),
        ],
      ),
    );
    if (reason == null) return;
    final reported = await viewModel.report(post, reason);
    if (!context.mounted) return;
    showMessage(
      context,
      reported
          ? 'Thanks for letting us know. This post is now hidden for you.'
          : 'Could not send the report. Check your internet.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPost = ref.watch(canPostProvider);
    final photos = [
      for (final photo in post.photos)
        if (photo.url != null || photo.bytes != null)
          CarouselPhoto(url: photo.url, bytes: photo.bytes),
    ];
    // Flat, like Instagram: no card, and photos reach both edges.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: context.colors.primary,
                child: Text(
                  post.author.characters.first.toUpperCase(),
                  style: TextStyle(color: context.colors.onPrimary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  post.author,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (post.isMine) ...[
                IconButton(
                  tooltip: 'Edit post',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _edit(context, ref),
                ),
                IconButton(
                  tooltip: 'Delete post',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => _delete(context, ref),
                ),
              ] else if (canPost)
                PopupMenuButton<String>(
                  tooltip: 'More',
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (choice) => choice == 'message'
                      ? context.push(Routes.thread(post.userId!, post.author))
                      : _report(context, ref),
                  itemBuilder: (_) => [
                    if (post.userId != null)
                      PopupMenuItem(
                        value: 'message',
                        child: Text('Message ${post.author}'),
                      ),
                    const PopupMenuItem(value: 'report', child: Text('Report')),
                  ],
                ),
            ],
          ),
        ),
        if (photos.isNotEmpty)
          AspectRatio(
            // Posts made before cropping keep the old 4:3.
            aspectRatio: post.shape?.aspectRatio ?? 4 / 3,
            // Swipe through several photos.
            child: PhotoCarousel(photos: photos),
          )
        else
          _caption(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: post.liked ? 'Unlike' : 'Like',
                icon: Icon(
                  post.liked ? Icons.favorite : Icons.favorite_border,
                  color: post.liked ? AppColors.alert : null,
                ),
                onPressed: canPost ? () => _like(context, ref) : null,
              ),
              Text('${post.likes}'),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Comments',
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () => unawaited(showCommentsSheet(context, post.id)),
              ),
              Text('${post.comments}'),
            ],
          ),
        ),
        // Under the actions when there is a photo, above them when not.
        if (photos.isNotEmpty) _caption(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            '${MaterialLocalizations.of(context).formatShortDate(post.date)}'
            '${post.isEdited ? ' · Edited' : ''}',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _caption() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
    child: Text(post.text),
  );
}

/// Asks for the new text. Closes with it, or with nothing when cancelled.
class _EditPostDialog extends StatefulWidget {
  const _EditPostDialog(this.text);

  final String text;

  @override
  State<_EditPostDialog> createState() => _EditPostDialogState();
}

class _EditPostDialogState extends State<_EditPostDialog> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit post'),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 500,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _text.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _text.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
