import 'package:flutter/foundation.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// The user's location, either read from the device or picked by hand.
abstract class LocationRepository extends ChangeNotifier {
  /// [UserLocation.fallback] until one is found or picked.
  UserLocation get location;

  /// Whether the user picked [location] by hand.
  bool get isManual;

  bool get isLocating;

  /// Updates from the device, unless the user picked a place by hand.
  Future<void> refresh();

  /// Switches to the device location. Returns false, and changes nothing, if it
  /// is not available.
  Future<bool> useDevice();

  /// Uses [place] from now on, including after a restart.
  Future<void> choose(UserLocation place);

  /// Places matching [query].
  Future<List<UserLocation>> search(String query);
}
