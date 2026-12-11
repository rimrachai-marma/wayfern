import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/user_location.dart';

class LocationState {
  const LocationState({
    this.location = UserLocation.fallback,
    this.isManual = false,
    this.isLocating = false,
  });

  /// [UserLocation.fallback] until one is found or picked.
  final UserLocation location;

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
