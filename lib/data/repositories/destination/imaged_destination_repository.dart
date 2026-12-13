import 'package:wayfern/data/repositories/destination/destination_image_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/destination_image.dart';

/// Wraps another repository and gives each destination its photos. The first
/// photo is the cover, so the photo a destination was stored with is only the
/// fallback for a place that has no photo rows.
class ImagedDestinationRepository extends DestinationRepository {
  ImagedDestinationRepository(this._inner, this._images);

  final DestinationRepository _inner;
  final DestinationImageRepository _images;

  List<Destination>? _source;
  Map<String, List<DestinationImage>>? _imagesSeen;
  List<Destination> _imaged = const [];

  @override
  List<Destination> get destinations {
    final source = _inner.destinations;
    final images = _images.byDestination;
    // Worked out again only when the catalogue or the photos were replaced.
    if (!identical(source, _source) || !identical(images, _imagesSeen)) {
      _source = source;
      _imagesSeen = images;
      _imaged = [
        for (final d in source) d.withImages(images[d.id] ?? const []),
      ];
    }
    return _imaged;
  }

  @override
  Future<void> load() => _inner.load();
}
