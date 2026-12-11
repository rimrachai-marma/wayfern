import 'package:flutter/foundation.dart';
import 'package:wayfern/domain/models/booking.dart';

abstract class BookingRepository extends ChangeNotifier {
  /// Newest first.
  List<Booking> get bookings;

  Future<void> add(Booking booking);

  Future<void> cancel(String id);
}
