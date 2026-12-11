import 'dart:async';

import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class HomeViewModel extends ViewModel {
  HomeViewModel({
    required AuthRepository authRepository,
    required DestinationRepository destinationRepository,
    required HistoryRepository historyRepository,
    required LocationRepository locationRepository,
  }) : _auth = authRepository,
       _location = locationRepository,
       _destinations = destinationRepository,
       _history = historyRepository,
       super([authRepository, historyRepository, locationRepository]) {
    unawaited(_location.refresh());
  }

  final AuthRepository _auth;
  final DestinationRepository _destinations;
  final HistoryRepository _history;
  final LocationRepository _location;
  String _category = allCategory;

  String get category => _category;
  String? get userName => _auth.account?.name;
  String get locationLabel => _location.location.label;
  bool get isLocating => _location.isLocating;

  /// Follows the selected category chip.
  List<Destination> get nearby => destinationsIn(
    DestinationSection.nearby,
    _destinations.destinations,
    category: _category,
    from: _location.location,
  );

  List<Destination> get recommended => _preview(DestinationSection.recommended);

  List<Destination> get favorites => _preview(DestinationSection.favorites);

  List<Destination> _preview(DestinationSection section) =>
      destinationsIn(section, _destinations.destinations).take(6).toList();

  List<Destination> get recentlyViewed =>
      _history.recentlyViewedIds.map(_destinations.findById).nonNulls.toList();

  void selectCategory(String category) {
    _category = category;
    notifyListeners();
  }
}
