import 'package:wayfern/domain/models/post.dart';

/// One line of a comment thread, ready to draw.
class ThreadLine {
  const ThreadLine({
    required this.comment,
    required this.depth,
    required this.replies,
    required this.expanded,
  });

  final Comment comment;

  /// 0 for a comment straight on the post, 1 for a reply to it, and so on.
  final int depth;

  /// Everything below this comment: replies, and replies to replies.
  final int replies;

  /// Whether the replies are showing.
  final bool expanded;
}

/// Puts comments in thread order: each comment is followed by its replies,
/// oldest first. Replies are only listed under a comment in [expanded].
/// A reply whose parent is missing is treated as a comment on the post.
List<ThreadLine> commentThread(
  List<Comment> comments, {
  Set<String> expanded = const {},
}) {
  final ids = {for (final c in comments) c.id};
  final children = <String?, List<Comment>>{};
  for (final comment in comments) {
    final parent = ids.contains(comment.parentId) ? comment.parentId : null;
    (children[parent] ??= []).add(comment);
  }
  for (final list in children.values) {
    list.sort((a, b) => a.date.compareTo(b.date));
  }

  int below(String id) {
    var count = 0;
    for (final child in children[id] ?? const <Comment>[]) {
      count += 1 + below(child.id);
    }
    return count;
  }

  final lines = <ThreadLine>[];
  void add(Comment comment, int depth) {
    final open = expanded.contains(comment.id);
    lines.add(
      ThreadLine(
        comment: comment,
        depth: depth,
        replies: below(comment.id),
        expanded: open,
      ),
    );
    if (!open) return;
    for (final child in children[comment.id] ?? const <Comment>[]) {
      add(child, depth + 1);
    }
  }

  for (final comment in children[null] ?? const <Comment>[]) {
    add(comment, 0);
  }
  return lines;
}
