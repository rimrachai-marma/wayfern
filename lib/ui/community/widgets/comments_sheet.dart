import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/domain/use_cases/comment_thread.dart';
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
  /// Replies are indented up to this deep, so a long thread stays readable.
  static const _maxIndent = 3;

  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  String? _error;

  /// The comment being answered, when writing a reply.
  Comment? _replyTo;

  /// Comments whose replies are showing. Replies start hidden.
  final _expanded = <String>{};

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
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

  void _reply(Comment comment) {
    setState(() => _replyTo = comment);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final provider = commentsViewModelProvider(widget.postId);
    final comments = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final canPost = ref.watch(canPostProvider);
    final muted = TextStyle(color: context.colors.onSurfaceVariant);
    final error = _error;
    final replyTo = _replyTo;

    void send() {
      if (_text.text.trim().isEmpty || _sending) return;
      final parent = replyTo;
      _run(
        () => viewModel.add(_text.text, parentId: parent?.id),
        onDone: () {
          _text.clear();
          setState(() {
            _replyTo = null;
            // Show the reply that was just written.
            if (parent != null) _expanded.add(parent.id);
          });
        },
      );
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
                AsyncValue(value: final list?) => _Thread(
                  lines: commentThread(list, expanded: _expanded),
                  maxIndent: _maxIndent,
                  canReply: canPost,
                  onReply: _reply,
                  onToggle: (id) => setState(() {
                    if (!_expanded.remove(id)) _expanded.add(id);
                  }),
                  onDelete: (comment) => _run(() => viewModel.delete(comment)),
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
            if (replyTo != null)
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Replying to ${replyTo.author}',
                        style: muted,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cancel reply',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _replyTo = null),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
              child: canPost
                  ? Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _text,
                            focusNode: _focus,
                            maxLength: 300,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => send(),
                            decoration: InputDecoration(
                              hintText: replyTo == null
                                  ? 'Add a comment'
                                  : 'Add a reply',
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

/// The comments in thread order, replies indented under what they answer.
class _Thread extends StatelessWidget {
  const _Thread({
    required this.lines,
    required this.maxIndent,
    required this.canReply,
    required this.onReply,
    required this.onToggle,
    required this.onDelete,
  });

  final List<ThreadLine> lines;
  final int maxIndent;
  final bool canReply;
  final ValueChanged<Comment> onReply;
  final ValueChanged<String> onToggle;
  final ValueChanged<Comment> onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: context.colors.onSurfaceVariant,
      fontSize: 13,
    );
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: lines.length,
      itemBuilder: (context, index) {
        final line = lines[index];
        final comment = line.comment;
        final indent = line.depth.clamp(0, maxIndent);
        return Padding(
          padding: EdgeInsets.fromLTRB(16 + indent * 22.0, 6, 8, 6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: indent == 0
                  ? null
                  : Border(
                      left: BorderSide(
                        color: context.colors.outlineVariant,
                        width: 2,
                      ),
                    ),
            ),
            child: Padding(
              padding: EdgeInsets.only(left: indent == 0 ? 0 : 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          comment.author,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(comment.text),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (canReply)
                              TextButton(
                                style: _smallButton,
                                onPressed: () => onReply(comment),
                                child: const Text('Reply'),
                              ),
                            if (line.replies > 0)
                              TextButton(
                                style: _smallButton,
                                onPressed: () => onToggle(comment.id),
                                child: Text(
                                  line.expanded
                                      ? 'Hide replies'
                                      : line.replies == 1
                                      ? 'View 1 reply'
                                      : 'View ${line.replies} replies',
                                  style: muted.copyWith(
                                    color: context.colors.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (comment.isMine)
                    IconButton(
                      tooltip: 'Delete comment',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => onDelete(comment),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static final _smallButton = TextButton.styleFrom(
    padding: const EdgeInsets.only(right: 14),
    minimumSize: const Size(0, 30),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}
