enum ListingKind { hotel, activity, package }

/// A place to stay, a thing to do, or a multi-day package at a destination.
class Listing {
  const Listing({
    required this.id,
    required this.destinationId,
    required this.kind,
    required this.name,
    required this.price,
    required this.rating,
    required this.description,
    this.days = 1,
    this.itinerary = const [],
  });

  final String id;
  final String destinationId;
  final ListingKind kind;
  final String name;

  /// In dollars: per room per night for a hotel, per person for an activity,
  /// and per person for the whole trip for a package.
  final int price;
  final double rating;
  final String description;

  /// How many days a package lasts. Always 1 for an activity.
  final int days;

  /// What happens on each day of a package, one entry per day.
  final List<String> itinerary;

  bool get isHotel => kind == ListingKind.hotel;

  bool get isPackage => kind == ListingKind.package;

  String get priceUnit => isHotel ? 'per night' : 'per person';
}
