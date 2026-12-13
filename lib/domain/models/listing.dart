import 'package:wayfern/domain/use_cases/room_capacity.dart';

enum ListingKind { hotel, activity, package, transport }

enum TransportMode { flight, train, bus, ferry }

/// Something to book at a destination: a place to stay, a thing to do, a
/// multi-day package, or a way to get there.
class Listing {
  const Listing({
    required this.id,
    required this.destinationId,
    required this.kind,
    required this.name,
    required this.price,
    required this.description,
    this.days = 1,
    this.itinerary = const [],
    this.mode,
    this.maxGuestsPerRoom = defaultGuestsPerRoom,
    this.discount = 0,
  });

  final String id;
  final String destinationId;
  final ListingKind kind;
  final String name;

  /// In dollars: per room per night for a hotel, per person for an activity or
  /// a ride, and per person for the whole trip for a package.
  final int price;
  final String description;

  /// How many days a package lasts. Always 1 for an activity.
  final int days;

  /// What happens on each day of a package, one entry per day.
  final List<String> itinerary;

  /// How a ride travels. Only set for [ListingKind.transport].
  final TransportMode? mode;

  /// Hotels only: the most guests one room takes.
  final int maxGuestsPerRoom;

  /// Percentage off, 0 when there is no offer. Not stored on the listing: it
  /// is the best running offer for its destination (see `withOffers`).
  final int discount;

  /// The same listing with another offer.
  Listing withDiscount(int percent) => Listing(
    id: id,
    destinationId: destinationId,
    kind: kind,
    name: name,
    price: price,
    description: description,
    days: days,
    itinerary: itinerary,
    mode: mode,
    maxGuestsPerRoom: maxGuestsPerRoom,
    discount: percent,
  );

  /// Builds a listing from a row of the Supabase `listings` table.
  factory Listing.fromJson(Map<String, dynamic> json) => Listing(
    id: json['id'] as String,
    destinationId: json['destination_id'] as String,
    kind: ListingKind.values.byName(json['kind'] as String),
    name: json['name'] as String,
    price: (json['price'] as num).toInt(),
    description: json['description'] as String,
    days: (json['days'] as num?)?.toInt() ?? 1,
    itinerary: [...?(json['itinerary'] as List<dynamic>?)?.cast<String>()],
    mode: json['mode'] == null
        ? null
        : TransportMode.values.byName(json['mode'] as String),
    maxGuestsPerRoom:
        (json['max_guests_per_room'] as num?)?.toInt() ?? defaultGuestsPerRoom,
  );

  bool get isHotel => kind == ListingKind.hotel;

  bool get isPackage => kind == ListingKind.package;

  String get priceUnit => isHotel ? 'per night' : 'per person';
}
