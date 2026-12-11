import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/quote.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';
import 'package:wayfern/utils/command.dart';
import 'package:wayfern/utils/result.dart';

class BookingViewModel extends ViewModel {
  BookingViewModel({
    required this.destination,
    required BookingRepository bookingRepository,
    DateTime Function() now = DateTime.now,
  }) : _bookings = bookingRepository,
       _now = now {
    final today = now();
    // Day arithmetic through the constructor is safe across clock changes.
    _checkIn = DateTime(today.year, today.month, today.day + 7);
    _checkOut = DateTime(today.year, today.month, today.day + 10);
  }

  static const maxGuests = 10;
  static const maxRooms = 5;

  final Destination destination;
  final BookingRepository _bookings;
  final DateTime Function() _now;

  late DateTime _checkIn;
  late DateTime _checkOut;
  int _guests = 2;
  int _rooms = 1;
  String? _coupon;

  DateTime get checkIn => _checkIn;
  DateTime get checkOut => _checkOut;
  int get guests => _guests;
  int get rooms => _rooms;

  int get nights => _utcDay(_checkOut).difference(_utcDay(_checkIn)).inDays;

  Quote get quote => Quote(
    pricePerNight: destination.price,
    nights: nights,
    rooms: _rooms,
    discountPercent: destination.discount,
    coupon: _coupon,
  );

  /// Returns false when the range is shorter than one night.
  bool setDates(DateTime checkIn, DateTime checkOut) {
    if (!_utcDay(checkOut).isAfter(_utcDay(checkIn))) return false;
    _checkIn = checkIn;
    _checkOut = checkOut;
    notifyListeners();
    return true;
  }

  void setGuests(int value) {
    _guests = value.clamp(1, maxGuests);
    notifyListeners();
  }

  void setRooms(int value) {
    _rooms = value.clamp(1, maxRooms);
    notifyListeners();
  }

  /// Returns whether the code was accepted.
  bool applyCoupon(String code) {
    _coupon = code;
    notifyListeners();
    return Quote.isValidCoupon(code);
  }

  late final confirm = Command0<void>(() async {
    await _bookings.add(
      Booking(
        id: 'WF${_now().microsecondsSinceEpoch}',
        destinationId: destination.id,
        checkIn: _checkIn,
        checkOut: _checkOut,
        guests: _guests,
        rooms: _rooms,
        total: quote.total,
      ),
    );
    return const Result.ok(null);
  });

  static DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}
