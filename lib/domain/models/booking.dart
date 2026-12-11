class Booking {
  const Booking({
    required this.id,
    required this.destinationId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.rooms,
    required this.total,
    this.cancelled = false,
    this.listingName,
    this.isActivity = false,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String,
    destinationId: json['destinationId'] as String,
    checkIn: DateTime.parse(json['checkIn'] as String),
    checkOut: DateTime.parse(json['checkOut'] as String),
    guests: json['guests'] as int,
    rooms: json['rooms'] as int,
    total: (json['total'] as num).toDouble(),
    cancelled: json['cancelled'] as bool,
    // Bookings saved by earlier versions have neither of these.
    listingName: json['listingName'] as String?,
    isActivity: json['isActivity'] as bool? ?? false,
  );

  final String id;
  final String destinationId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final double total;
  final bool cancelled;

  /// The hotel or activity booked. Null for a stay booked on the destination.
  final String? listingName;

  /// An activity happens on [checkIn], for [guests] people, and has no rooms.
  /// A package also has no rooms, but runs until [checkOut].
  final bool isActivity;

  Booking copyWith({bool? cancelled}) => Booking(
    id: id,
    destinationId: destinationId,
    checkIn: checkIn,
    checkOut: checkOut,
    guests: guests,
    rooms: rooms,
    total: total,
    cancelled: cancelled ?? this.cancelled,
    listingName: listingName,
    isActivity: isActivity,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'destinationId': destinationId,
    'checkIn': checkIn.toIso8601String(),
    'checkOut': checkOut.toIso8601String(),
    'guests': guests,
    'rooms': rooms,
    'total': total,
    'cancelled': cancelled,
    'listingName': listingName,
    'isActivity': isActivity,
  };
}
