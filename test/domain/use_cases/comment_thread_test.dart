import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/domain/use_cases/comment_thread.dart';

Comment comment(String id, int minute, {String? parent}) => Comment(
  id: id,
  postId: 'p',
  author: 'Author $id',
  text: 'Text $id',
  date: DateTime(2026, 12, 11, 10, minute),
  parentId: parent,
);

void main() {
  // a (oldest) has replies b and d; b has reply c; e is a comment on the post.
  final comments = [
    comment('e', 5),
    comment('d', 4, parent: 'a'),
    comment('c', 3, parent: 'b'),
    comment('b', 2, parent: 'a'),
    comment('a', 1),
  ];

  String order(List<ThreadLine> lines) => lines.map((l) => l.comment.id).join();

  test('with nothing expanded only the top comments show, oldest first', () {
    final lines = commentThread(comments);

    expect(order(lines), 'ae');
    expect(lines.first.replies, 3);
    expect(lines.first.expanded, isFalse);
    expect(lines.last.replies, 0);
  });

  test('replies follow their comment, oldest first, with their depth', () {
    final lines = commentThread(comments, expanded: {'a', 'b'});

    expect(order(lines), 'abcde');
    expect(lines.map((l) => l.depth), [0, 1, 2, 1, 0]);
    expect(lines[1].replies, 1);
  });

  test('replies stay hidden under a comment that is not expanded', () {
    // b is expanded but its parent a is not, so b is not even listed.
    expect(order(commentThread(comments, expanded: {'b'})), 'ae');
  });

  test('a reply whose parent is gone becomes a comment on the post', () {
    final lines = commentThread([comment('x', 1, parent: 'missing')]);

    expect(order(lines), 'x');
    expect(lines.single.depth, 0);
  });
}
