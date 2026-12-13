import 'package:wayfern/data/repositories/destination/destination_image_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/sample_images.dart';
import 'package:wayfern/domain/models/destination_image.dart';

/// Demo mode: each sample destination's own photo is its cover, followed by
/// the extra sample photos.
class DestinationImageRepositoryLocal extends DestinationImageRepository {
  @override
  final Map<String, List<DestinationImage>> byDestination = {
    for (final d in sampleDestinations)
      d.id: [DestinationImage(url: d.imageUrl), ...?sampleExtraImages[d.id]],
  };

  @override
  Future<void> load() async {}
}
