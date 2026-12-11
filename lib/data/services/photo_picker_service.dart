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
    if (file == null) return null;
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
