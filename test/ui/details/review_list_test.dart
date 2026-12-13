import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/domain/use_cases/sort_reviews.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/review_card.dart';
import 'package:wayfern/ui/details/widgets/reviews_screen.dart';
import 'package:wayfern/ui/details/widgets/reviews_section.dart';

/// A view model that shows fixed reviews, to test with a big crowd.
class _Fixed extends ReviewsViewModel {
  _Fixed(this.fixed) : super('phuket');

  final ReviewsState fixed;

  @override
  ReviewsState build() => fixed;
}

Review review(String author, int rating, int day, {String? comment}) => Review(
  destinationId: 'phuket',
  author: author,
  rating: rating,
  comment: comment ?? 'Comment from $author',
  date: DateTime(2026, 12, day),
);

Widget app(Widget child, ReviewsState state) => ProviderScope(
  overrides: [
    reviewsViewModelProvider('phuket').overrideWith(() => _Fixed(state)),
  ],
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  final phuket = sampleDestinations.firstWhere((d) => d.id == 'phuket');
  // r1 is the oldest, r6 the newest.
  final crowd = [for (var i = 1; i <= 6; i++) review('r$i', i <= 3 ? 5 : 2, i)];

  test('sorts by newest, highest or lowest, newest first on a tie', () {
    String order(ReviewSort sort) =>
        sortReviews(crowd, sort).map((r) => r.author).join(' ');

    expect(order(ReviewSort.newest), 'r6 r5 r4 r3 r2 r1');
    expect(order(ReviewSort.highest), 'r3 r2 r1 r6 r5 r4');
    // The 2-star reviews (r4 to r6) come first, newest first.
    expect(order(ReviewSort.lowest), 'r6 r5 r4 r3 r2 r1');
  });

  testWidgets('the details page shows the latest 3 and a See all button', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const SingleChildScrollView(child: ReviewsSection('phuket')), (
        mine: review('Me', 4, 7),
        others: crowd,
        canPost: true,
      )),
    );

    // Mine, then the 3 newest of the others.
    expect(find.byType(ReviewCard), findsNWidgets(4));
    expect(find.text('Me (you)'), findsOneWidget);
    expect(find.text('r6'), findsOneWidget);
    expect(find.text('r4'), findsOneWidget);
    expect(find.text('r3'), findsNothing);
    expect(find.text('See all 7 reviews'), findsOneWidget);
  });

  testWidgets('no See all button when everything is already shown', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const SingleChildScrollView(child: ReviewsSection('phuket')), (
        mine: null,
        others: crowd.take(3).toList(),
        canPost: true,
      )),
    );

    expect(find.byType(ReviewCard), findsNWidgets(3));
    expect(find.textContaining('See all'), findsNothing);
  });

  testWidgets('a long comment is cut, and Read more shows all of it', (
    tester,
  ) async {
    final long = List.filled(60, 'wonderful').join(' ');
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: ReviewCard(review('Long', 5, 1, comment: long)),
        ),
        (mine: null, others: const [], canPost: true),
      ),
    );

    expect(find.text('Read more'), findsOneWidget);
    expect(tester.widget<Text>(find.text(long)).maxLines, 3);

    await tester.tap(find.text('Read more'));
    await tester.pump();
    expect(find.text('Show less'), findsOneWidget);
    expect(tester.widget<Text>(find.text(long)).maxLines, isNull);
  });

  testWidgets('a short comment has no Read more', (tester) async {
    await tester.pumpWidget(
      app(SingleChildScrollView(child: ReviewCard(review('Short', 5, 1))), (
        mine: null,
        others: const [],
        canPost: true,
      )),
    );

    expect(find.text('Read more'), findsNothing);
  });

  testWidgets('the Reviews screen counts and sorts every review', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewsViewModelProvider('phuket').overrideWith(
            () => _Fixed((mine: null, others: crowd, canPost: true)),
          ),
        ],
        child: MaterialApp(home: ReviewsScreen(destination: phuket)),
      ),
    );

    expect(find.text('6 reviews'), findsOneWidget);
    double top(String author) => tester.getTopLeft(find.text(author)).dy;
    expect(top('r6') < top('r1'), isTrue);

    await tester.tap(find.text('Highest'));
    await tester.pump();
    expect(top('r3') < top('r6'), isTrue);
  });
}
