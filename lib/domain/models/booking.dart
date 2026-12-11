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
  );

  final String id;
  final String destinationId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final double total;
  final bool cancelled;

  Booking copyWith({bool? cancelled}) => Booking(
    id: id,
    destinationId: destinationId,
    checkIn: checkIn,
    checkOut: checkOut,
    guests: guests,
    rooms: rooms,
    total: total,
    cancelled: cancelled ?? this.cancelled,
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
  };
}
