import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/user_location.dart';

class LocationRepositoryDevice extends LocationRepository {
  static const _key = 'manualLocation';

  Future<bool>? _pending;

  /// Counts manual choices, so a slow device lookup can't overwrite a newer one.
  int _choices = 0;

  LocalStorageService get _storage => ref.read(localStorageServiceProvider);

  @override
  LocationState build() {
    final saved = _readSaved(ref.watch(localStorageServiceProvider));
    return saved == null
        ? const LocationState()
        : LocationState(location: saved, isManual: true);
  }

  @override
  Future<void> refresh() async {
    if (!state.isManual) await useDevice();
  }

  @override
  Future<bool> useDevice() {
    final pending = _pending;
    if (pending != null) return pending;
    state = LocationState(
      location: state.location,
      isManual: state.isManual,
      isLocating: true,
    );
    return _pending = _locate();
  }

  @override
  Future<void> choose(UserLocation place) async {
    _choices++;
    _pending = null;
    state = LocationState(location: place, isManual: true);
    await _storage.setStringList(_key, [
      '${place.lat}',
      '${place.lng}',
      place.label,
    ]);
  }

  @override
  Future<List<UserLocation>> search(String query) =>
      ref.read(geocodingServiceProvider).search(query);

  Future<bool> _locate() async {
    final choicesBefore = _choices;
    var found = false;
    try {
      final at = await ref.read(locationServiceProvider).currentPosition();
      if (at == null) return false;
      final here = UserLocation(
        lat: at.lat,
        lng: at.lng,
        label: await _nameOf(at),
      );
      found = true;
      if (choicesBefore != _choices) return true;
      state = LocationState(location: here, isLocating: true);
      await _storage.remove(_key);
      return true;
    } on Exception catch (error) {
      debugPrint('Could not get the location: $error');
      return false;
    } finally {
      if (choicesBefore == _choices) {
        _pending = null;
        state = LocationState(
          location: state.location,
          isManual: state.isManual,
          isUnavailable: !found && state.location == null,
        );
      }
    }
  }

  /// The position is still useful if its name can't be looked up.
  Future<String> _nameOf(Coordinates at) async {
    try {
      final name = await ref.read(geocodingServiceProvider).placeName(at);
      return name ?? 'Your location';
    } on Exception catch (error) {
      debugPrint('Could not name the location: $error');
      return 'Your location';
    }
  }

  UserLocation? _readSaved(LocalStorageService storage) {
    final saved = storage.getStringList(_key);
    if (saved == null || saved.length != 3) return null;
    final lat = double.tryParse(saved[0]);
    final lng = double.tryParse(saved[1]);
    if (lat == null || lng == null) return null;
    return UserLocation(lat: lat, lng: lng, label: saved[2]);
  }
}
