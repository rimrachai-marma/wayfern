import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:wayfern/domain/models/post.dart';

/// Instagram's width: sharp on a phone and small to upload.
const _maxWidth = 1080;

/// The centred part of an image that has [shape]: what is kept when the user
/// does not move the photo. As fractions of the width and height.
ui.Rect centredCrop(ui.Size image, PhotoShape shape) {
  final wanted = shape.aspectRatio;
  final actual = image.width / image.height;
  final width = actual > wanted ? wanted / actual : 1.0;
  final height = actual > wanted ? 1.0 : actual / wanted;
  return ui.Rect.fromLTWH((1 - width) / 2, (1 - height) / 2, width, height);
}

/// Cuts [area] (fractions of the whole) out of [image] and returns it as a
/// JPEG in [shape].
Future<PickedPhoto> cropPhoto(
  ui.Image image,
  ui.Rect area,
  PhotoShape shape,
) async {
  final source = ui.Rect.fromLTWH(
    area.left * image.width,
    area.top * image.height,
    area.width * image.width,
    area.height * image.height,
  );
  final width = math.min(_maxWidth, source.width.round());
  final height = (width / shape.aspectRatio).round();
  final target = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());

  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    // JPEG has no transparency, so see-through parts become white.
    ..drawRect(target, ui.Paint()..color = const ui.Color(0xFFFFFFFF))
    ..drawImageRect(
      image,
      source,
      target,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
  final picture = recorder.endRecording();
  final cropped = await picture.toImage(width, height);
  final pixels = await cropped.toByteData();
  picture.dispose();
  cropped.dispose();

  final jpeg = img.encodeJpg(
    img.Image.fromBytes(
      width: width,
      height: height,
      bytes: pixels!.buffer,
      numChannels: 4,
    ),
    quality: 85,
  );
  return PickedPhoto(bytes: jpeg, contentType: 'image/jpeg', shape: shape);
}
