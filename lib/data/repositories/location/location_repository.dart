import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/user_location.dart';

class LocationState {
  const LocationState({
    this.location,
    this.isManual = false,
    this.isLocating = false,
    this.isUnavailable = false,
  });

  /// Null until one is found or picked. There is no made-up default.
  final UserLocation? location;

  /// The device could not give a location and none was picked, so the user has
  /// to be asked for one.
  final bool isUnavailable;

  /// Whether the user picked [location] by hand.
  final bool isManual;

  final bool isLocating;
}

/// The user's location, either read from the device or picked by hand.
abstract class LocationRepository extends Notifier<LocationState> {
  /// Updates from the device, unless the user picked a place by hand.
  Future<void> refresh();

  /// Switches to the device location. Returns false, and keeps the current
  /// place, if it is not available.
  Future<bool> useDevice();

  /// Uses [place] from now on, including after a restart.
  Future<void> choose(UserLocation place);

  /// Places matching [query].
  Future<List<UserLocation>> search(String query);
}
