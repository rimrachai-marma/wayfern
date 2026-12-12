import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/domain/models/direct_message.dart';

void main() {
  final baseline = DateTime(2026, 12, 10);

  DirectMessage message(String partner, DateTime date, {bool mine = false}) =>
      DirectMessage(
        id: '$partner-$date',
        partnerId: partner,
        partnerName: partner,
        text: 'hi',
        date: date,
        isMine: mine,
      );

  test('messages from before tracking began count as read', () {
    final marks = ReadMarks(baseline: baseline);

    expect(marks.isUnread(message('a', DateTime(2026, 12, 9))), isFalse);
    expect(marks.isUnread(message('a', DateTime(2026, 12, 11))), isTrue);
  });

  test('your own messages are never unread', () {
    final marks = ReadMarks(baseline: baseline);

    expect(
      marks.isUnread(message('a', DateTime(2026, 12, 11), mine: true)),
      isFalse,
    );
  });

  test('reading a conversation clears only that conversation', () {
    final marks = ReadMarks(baseline: baseline)
        .reading('a', DateTime(2026, 12, 12));

    expect(marks.isUnread(message('a', DateTime(2026, 12, 11))), isFalse);
    expect(marks.isUnread(message('b', DateTime(2026, 12, 11))), isTrue);
    expect(marks.isUnread(message('a', DateTime(2026, 12, 13))), isTrue);
  });

  test('the read mark never moves backwards', () {
    final marks = ReadMarks(baseline: baseline)
        .reading('a', DateTime(2026, 12, 12));

    final same = marks.reading('a', DateTime(2026, 12, 11));

    expect(identical(same, marks), isTrue);
  });
}
