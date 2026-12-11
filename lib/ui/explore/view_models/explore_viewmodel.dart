import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class ExploreViewModel extends ViewModel {
  ExploreViewModel({required DestinationRepository destinationRepository})
    : _destinations = destinationRepository;

  final DestinationRepository _destinations;
  String _category = allCategory;

  String get category => _category;

  List<String> get countries =>
      _destinations.destinations.map((d) => d.country).toSet().toList()..sort();

  List<Destination> get popular =>
      searchDestinations(_destinations.destinations, category: _category);

  void selectCategory(String value) {
    _category = value;
    notifyListeners();
  }
}
