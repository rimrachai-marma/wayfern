/// Where distances are measured from.
class UserLocation {
  const UserLocation({
    required this.lat,
    required this.lng,
    required this.label,
  });

  /// Used until the device shares its position, or if it never does.
  static const fallback = UserLocation(
    lat: 41.0082,
    lng: 28.9784,
    label: 'Istanbul, Turkey',
  );

  final double lat;
  final double lng;

  /// "City, Country", for display.
  final String label;
}
