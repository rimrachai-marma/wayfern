import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/services/photo_crop_service.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/widgets/crop_screen.dart';

/// A plain [width] by [height] picture, as PNG bytes.
Future<Uint8List> picture(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF008080), BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<ui.Size> sizeOf(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  return ui.Size(image.width.toDouble(), image.height.toDouble());
}

void main() {
  test('the middle of a wide photo is kept for a square', () {
    final area = centredCrop(const Size(2000, 1000), PhotoShape.square);

    expect(area, const Rect.fromLTWH(0.25, 0, 0.5, 1));
  });

  test('a tall photo loses its top and bottom for 4:5', () {
    final area = centredCrop(const Size(800, 2000), PhotoShape.portrait);

    expect(area.width, 1);
    expect(area.height, closeTo(0.5, 0.001));
    expect(area.top, closeTo(0.25, 0.001));
  });

  test('the shape is read back from the stored file name', () {
    expect(PhotoShape.fromPath('me/1_4x5.jpeg'), PhotoShape.portrait);
    expect(PhotoShape.fromPath('me/1_1x1.jpeg'), PhotoShape.square);
    expect(PhotoShape.fromPath('me/1.jpeg'), isNull);
  });

  testWidgets('every photo is cropped to the chosen shape', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photos = await tester.runAsync(
      () async => [
        PickedPhoto(bytes: await picture(1600, 900), contentType: 'image/png'),
        PickedPhoto(bytes: await picture(600, 1200), contentType: 'image/png'),
      ],
    );
    List<PickedPhoto>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showCropScreen(context, photos!),
            child: const Text('open'),
          ),
        ),
      ),
    );
    Future<void> wait() async {
      // Decoding and encoding run outside the test's fake time, one step at
      // a time.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.text('open'));
    await tester.pump();
    await wait();
    expect(find.text('Crop 1 of 2'), findsOneWidget);
    await tester.tap(find.text('4:5'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await wait();
    await wait();

    expect(result, hasLength(2));
    for (final photo in result!) {
      expect(photo.shape, PhotoShape.portrait);
      expect(photo.contentType, 'image/jpeg');
      final size = await tester.runAsync(() => sizeOf(photo.bytes));
      expect(size!.width / size.height, closeTo(0.8, 0.01));
    }
  });
}
