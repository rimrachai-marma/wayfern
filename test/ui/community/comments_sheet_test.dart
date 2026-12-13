import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/community/community_repository_local.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/comments_sheet.dart';

void main() {
  late CommunityRepositoryLocal repository;

  setUp(() => repository = CommunityRepositoryLocal());

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          communityRepositoryProvider.overrideWithValue(repository),
          canPostProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showCommentsSheet(context, 'sample0'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
  }

  testWidgets('reply to a comment, then to the reply: a nested thread', (
    tester,
  ) async {
    await open(tester);
    await send(tester, 'First comment');
    expect(find.text('First comment'), findsOneWidget);
    expect(find.text('Add a comment'), findsOneWidget);

    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Replying to'), findsOneWidget);
    expect(find.text('Add a reply'), findsOneWidget);

    await send(tester, 'A reply');
    // The reply shows at once, and the reply bar is gone.
    expect(find.text('A reply'), findsOneWidget);
    expect(find.textContaining('Replying to'), findsNothing);
    expect(find.text('Hide replies'), findsOneWidget);

    // Reply to the reply (the second Reply button).
    await tester.tap(find.text('Reply').last);
    await tester.pumpAndSettle();
    await send(tester, 'A reply to the reply');
    // It shows at once too, one level further in.
    expect(find.text('A reply to the reply'), findsOneWidget);

    // The deeper reply is indented further than the first reply.
    double left(String text) => tester.getTopLeft(find.text(text)).dx;
    expect(left('First comment') < left('A reply'), isTrue);
    expect(left('A reply') < left('A reply to the reply'), isTrue);
  });

  testWidgets('replies can be hidden and shown', (tester) async {
    await open(tester);
    await send(tester, 'Top');
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    await send(tester, 'Under it');
    expect(find.text('Under it'), findsOneWidget);

    await tester.tap(find.text('Hide replies'));
    await tester.pumpAndSettle();
    expect(find.text('Under it'), findsNothing);
    expect(find.text('View 1 reply'), findsOneWidget);
  });

  testWidgets('cancel a reply goes back to a plain comment', (tester) async {
    await open(tester);
    await send(tester, 'Top');
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cancel reply'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Replying to'), findsNothing);
    expect(find.text('Add a comment'), findsOneWidget);
  });

  testWidgets('deleting a comment also removes its replies', (tester) async {
    await open(tester);
    await send(tester, 'Top');
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    await send(tester, 'Under it');

    // The first delete button belongs to the top comment.
    await tester.tap(find.byTooltip('Delete comment').first);
    await tester.pumpAndSettle();

    expect(find.text('Top'), findsNothing);
    expect(find.text('Under it'), findsNothing);
    expect(find.text('No comments yet.'), findsOneWidget);
  });
}
