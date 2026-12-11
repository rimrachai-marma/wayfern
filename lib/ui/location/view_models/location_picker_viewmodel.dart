import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/user_location.dart';

final locationPickerViewModelProvider =
    NotifierProvider.autoDispose<LocationPickerViewModel, LocationPickerState>(
      LocationPickerViewModel.new,
    );

class LocationPickerState {
  const LocationPickerState({
    this.results = const [],
    this.isBusy = false,
    this.message,
  });

  final List<UserLocation> results;
  final bool isBusy;

  /// Why there is nothing to show, if something went wrong.
  final String? message;
}

class LocationPickerViewModel extends Notifier<LocationPickerState> {
  @override
  LocationPickerState build() => const LocationPickerState();

  LocationRepository get _location =>
      ref.read(locationRepositoryProvider.notifier);

  Future<void> search(String query) async {
    final text = query.trim();
    if (text.isEmpty || state.isBusy) return;
    final repository = _location;
    state = LocationPickerState(results: state.results, isBusy: true);
    LocationPickerState next;
    try {
      final results = await repository.search(text);
      next = LocationPickerState(
        results: results,
        message: results.isEmpty ? 'No places found for "$text"' : null,
      );
    } on Exception {
      next = const LocationPickerState(
        message: 'Search failed. Check your connection and try again.',
      );
    }
    // The sheet may have been closed while waiting.
    if (ref.mounted) state = next;
  }

  /// Returns true if the device location is now in use.
  Future<bool> useCurrentLocation() async {
    if (state.isBusy) return false;
    state = LocationPickerState(results: state.results, isBusy: true);
    final found = await _location.useDevice();
    if (ref.mounted) {
      state = LocationPickerState(
        results: state.results,
        message: found
            ? null
            : 'Location access is blocked or off. Search for a city instead.',
      );
    }
    return found;
  }

  Future<void> choose(UserLocation place) => _location.choose(place);
}
