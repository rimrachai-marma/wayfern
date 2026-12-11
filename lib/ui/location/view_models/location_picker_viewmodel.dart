import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class LocationPickerViewModel extends ViewModel {
  LocationPickerViewModel({required LocationRepository locationRepository})
    : _location = locationRepository;

  final LocationRepository _location;

  List<UserLocation> _results = const [];
  bool _isBusy = false;
  String? _message;

  List<UserLocation> get results => _results;
  bool get isBusy => _isBusy;

  /// Why there is nothing to show, if something went wrong.
  String? get message => _message;

  Future<void> search(String query) async {
    final text = query.trim();
    if (text.isEmpty || _isBusy) return;
    _start();
    try {
      _results = await _location.search(text);
      if (_results.isEmpty) _message = 'No places found for "$text"';
    } on Exception {
      _results = const [];
      _message = 'Search failed. Check your connection and try again.';
    }
    _finish();
  }

  /// Returns true if the device location is now in use.
  Future<bool> useCurrentLocation() async {
    if (_isBusy) return false;
    _start();
    final found = await _location.useDevice();
    if (!found) {
      _message =
          'Location access is blocked or off. Search for a city instead.';
    }
    _finish();
    return found;
  }

  Future<void> choose(UserLocation place) => _location.choose(place);

  void _start() {
    _isBusy = true;
    _message = null;
    notifyListeners();
  }

  void _finish() {
    _isBusy = false;
    notifyListeners();
  }
}
