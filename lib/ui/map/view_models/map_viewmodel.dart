import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class MapViewModel extends ViewModel {
  MapViewModel({required DestinationRepository destinationRepository})
    : _destinations = destinationRepository;

  final DestinationRepository _destinations;
  String _query = '';
  String _category = allCategory;
  String _selectedId = 'eiffel';

  String get category => _category;

  List<Destination> get visible => searchDestinations(
    _destinations.destinations,
    query: _query,
    category: _category,
  );

  /// The highlighted destination, or null when nothing matches the filters.
  Destination? get selected {
    final matches = visible;
    return matches.where((d) => d.id == _selectedId).firstOrNull ??
        matches.firstOrNull;
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  /// Applies new filters and highlights the first match.
  void filter({String? query, String? category}) {
    _query = query ?? _query;
    _category = category ?? _category;
    _selectedId = visible.firstOrNull?.id ?? _selectedId;
    notifyListeners();
  }
}
