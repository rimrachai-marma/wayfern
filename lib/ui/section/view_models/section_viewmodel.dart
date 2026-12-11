import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class SectionViewModel extends ViewModel {
  SectionViewModel({
    required this.section,
    required DestinationRepository destinationRepository,
    required LocationRepository locationRepository,
    String initialCategory = allCategory,
  }) : _destinations = destinationRepository,
       _location = locationRepository,
       _category = initialCategory,
       super([locationRepository]);

  final DestinationSection section;
  final DestinationRepository _destinations;
  final LocationRepository _location;
  String _category;

  String get category => _category;

  List<Destination> get places => destinationsIn(
    section,
    _destinations.destinations,
    category: _category,
    from: _location.location,
  );

  void selectCategory(String value) {
    _category = value;
    notifyListeners();
  }
}
