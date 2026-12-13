/// Where distances are measured from.
class UserLocation {
  const UserLocation({
    required this.lat,
    required this.lng,
    required this.label,
  });

  final double lat;
  final double lng;

  /// "City, Country", for display.
  final String label;
}
