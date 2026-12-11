import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/destination.dart';

/// Built-in sample catalogue.
class DestinationRepositoryLocal extends DestinationRepository {
  @override
  List<Destination> get destinations => sampleDestinations;

  @override
  Future<void> load() async {}
}
