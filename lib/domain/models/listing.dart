enum ListingKind { hotel, activity }

/// A place to stay or a thing to do at a destination.
class Listing {
  const Listing({
    required this.id,
    required this.destinationId,
    required this.kind,
    required this.name,
    required this.price,
    required this.rating,
    required this.description,
  });

  final String id;
  final String destinationId;
  final ListingKind kind;
  final String name;

  /// In dollars: per room per night for a hotel, per person for an activity.
  final int price;
  final double rating;
  final String description;

  bool get isHotel => kind == ListingKind.hotel;

  String get priceUnit => isHotel ? 'per night' : 'per person';
}
