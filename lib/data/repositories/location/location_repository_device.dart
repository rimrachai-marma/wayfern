import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';

class LocationRepositoryDevice extends LocationRepository {
  LocationRepositoryDevice({
    required this._locationService,
    required this._geocodingService,
    required this._storage,
  }) {
    final saved = _readSaved();
    if (saved != null) {
      _location = saved;
      _isManual = true;
    }
  }

  static const _key = 'manualLocation';

  final LocationService _locationService;
  final GeocodingService _geocodingService;
  final LocalStorageService _storage;

  UserLocation _location = UserLocation.fallback;
  bool _isManual = false;
  Future<bool>? _pending;

  /// Counts manual choices, so a slow device lookup can't overwrite a newer one.
  int _choices = 0;

  @override
  UserLocation get location => _location;

  @override
  bool get isManual => _isManual;

  @override
  bool get isLocating => _pending != null;

  @override
  Future<void> refresh() async {
    if (!_isManual) await useDevice();
  }

  @override
  Future<bool> useDevice() => _pending ??= _locate();

  @override
  Future<void> choose(UserLocation place) async {
    _choices++;
    _pending = null;
    _location = place;
    _isManual = true;
    notifyListeners();
    await _storage.setStringList(_key, [
      '${place.lat}',
      '${place.lng}',
      place.label,
    ]);
  }

  @override
  Future<List<UserLocation>> search(String query) =>
      _geocodingService.search(query);

  Future<bool> _locate() async {
    final choicesBefore = _choices;
    try {
      // Waits for the position before notifying, so this is safe to call while
      // widgets are being built.
      final at = await _locationService.currentPosition();
      if (at == null) return false;
      final found = UserLocation(
        lat: at.lat,
        lng: at.lng,
        label: await _nameOf(at),
      );
      if (choicesBefore != _choices) return true;
      _location = found;
      _isManual = false;
      await _storage.remove(_key);
      return true;
    } on Exception catch (error) {
      debugPrint('Could not get the location: $error');
      return false;
    } finally {
      if (choicesBefore == _choices) {
        _pending = null;
        notifyListeners();
      }
    }
  }

  /// The position is still useful if its name can't be looked up.
  Future<String> _nameOf(Coordinates at) async {
    try {
      return await _geocodingService.placeName(at) ?? 'Your location';
    } on Exception catch (error) {
      debugPrint('Could not name the location: $error');
      return 'Your location';
    }
  }

  UserLocation? _readSaved() {
    final saved = _storage.getStringList(_key);
    if (saved == null || saved.length != 3) return null;
    final lat = double.tryParse(saved[0]);
    final lng = double.tryParse(saved[1]);
    if (lat == null || lng == null) return null;
    return UserLocation(lat: lat, lng: lng, label: saved[2]);
  }
}
