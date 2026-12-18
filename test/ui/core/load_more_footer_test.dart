import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/load_more_footer.dart';

void main() {
  Widget app(Future<bool> Function() onLoadMore) => MaterialApp(
    home: Scaffold(body: LoadMoreFooter(onLoadMore: onLoadMore)),
  );

  testWidgets('asks for the next page as soon as it shows', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      app(() async {
        asked++;
        return true;
      }),
    );
    await tester.pump();

    expect(asked, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a failure shows a button, and does not ask again alone', (
    tester,
  ) async {
    var asked = 0;
    var works = false;
    await tester.pumpWidget(
      app(() async {
        asked++;
        return works;
      }),
    );
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(find.text('Try again'), findsOneWidget);

    works = true;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(asked, 2);
    expect(find.text('Try again'), findsNothing);
  });
}
