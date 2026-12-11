import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/community/view_models/comments_viewmodel.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

Future<void> showCommentsSheet(BuildContext context, String postId) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CommentsSheet(postId),
  );
}

class _CommentsSheet extends ConsumerStatefulWidget {
  const _CommentsSheet(this.postId);

  final String postId;

  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final _text = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<bool> Function() change, {
    VoidCallback? onDone,
  }) async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final done = await change();
    if (!mounted) return;
    if (done) onDone?.call();
    setState(() {
      _sending = false;
      _error = done ? null : 'That did not work. Check your internet.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = commentsViewModelProvider(widget.postId);
    final comments = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final canPost = ref.watch(canPostProvider);
    final muted = TextStyle(color: context.colors.onSurfaceVariant);
    final error = _error;

    void send() {
      if (_text.text.trim().isEmpty || _sending) return;
      _run(() => viewModel.add(_text.text), onDone: _text.clear);
    }

    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: [
            Expanded(
              child: switch (comments) {
                AsyncValue(value: final list?) when list.isEmpty => Center(
                  child: Text('No comments yet.', style: muted),
                ),
                AsyncValue(value: final list?) => ListView(
                  children: [
                    for (final comment in list)
                      ListTile(
                        title: Text(
                          comment.author,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(comment.text),
                        trailing: comment.isMine
                            ? IconButton(
                                tooltip: 'Delete comment',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    _run(() => viewModel.delete(comment)),
                              )
                            : null,
                      ),
                  ],
                ),
                AsyncError() => Center(
                  child: Text('Could not load comments.', style: muted),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (error != null)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
              child: canPost
                  ? Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _text,
                            maxLength: 300,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => send(),
                            decoration: const InputDecoration(
                              hintText: 'Add a comment',
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Send',
                          icon: const Icon(Icons.send),
                          onPressed: _sending ? null : send,
                        ),
                      ],
                    )
                  : Text('Log in to comment.', style: muted),
            ),
          ],
        ),
      ),
    );
  }
}
