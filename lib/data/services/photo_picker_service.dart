import 'package:image_picker/image_picker.dart';
import 'package:wayfern/domain/models/post.dart';

/// Lets the user choose a photo from their device.
class PhotoPickerService {
  const PhotoPickerService();

  /// Returns null if the user backs out.
  Future<PickedPhoto?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      // Shrinks big camera photos so they upload quickly.
      maxWidth: 1600,
      imageQuality: 80,
    );
    return file == null ? null : _read(file);
  }

  /// Several photos at once, at most [limit]. Empty if the user backs out.
  Future<List<PickedPhoto>> pickMany({required int limit}) async {
    final files = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      imageQuality: 80,
      limit: limit,
    );
    return [for (final file in files.take(limit)) await _read(file)];
  }

  Future<PickedPhoto> _read(XFile file) async {
    final name = file.name.toLowerCase();
    return PickedPhoto(
      bytes: await file.readAsBytes(),
      contentType:
          file.mimeType ??
          (name.endsWith('.png')
              ? 'image/png'
              : name.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg'),
    );
  }
}
