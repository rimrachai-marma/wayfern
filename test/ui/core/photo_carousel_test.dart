import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/photo_carousel.dart';

// A 1x1 transparent PNG, so nothing needs the network.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xDC, 0xCC, 0x59, 0xE7, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Widget app(List<CarouselPhoto> photos) => MaterialApp(
  home: Scaffold(
    body: SizedBox(
      width: 300,
      height: 300,
      child: PhotoCarousel(photos: photos),
    ),
  ),
);

void main() {
  testWidgets('several photos show a counter, and swiping moves on', (
    tester,
  ) async {
    await tester.pumpWidget(
      app([for (var i = 0; i < 3; i++) CarouselPhoto(bytes: _png)]),
    );

    expect(find.text('1/3'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
  });

  testWidgets('one photo has no counter', (tester) async {
    await tester.pumpWidget(app([CarouselPhoto(bytes: _png)]));

    expect(find.textContaining('/'), findsNothing);
  });

  testWidgets('shows who took the photo', (tester) async {
    await tester.pumpWidget(
      app([CarouselPhoto(bytes: _png, credit: 'Ann, CC BY 4.0')]),
    );

    expect(find.text('Photo: Ann, CC BY 4.0'), findsOneWidget);
  });

  testWidgets('tapping a photo opens it full screen', (tester) async {
    await tester.pumpWidget(
      app([for (var i = 0; i < 2; i++) CarouselPhoto(bytes: _png)]),
    );

    await tester.tap(find.byType(PageView));
    await tester.pumpAndSettle();

    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsWidgets);
  });
}
