import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/booking.dart';

/// The user's bookings, newest first.
abstract class BookingRepository extends Notifier<List<Booking>> {
  Future<void> add(Booking booking);

  Future<void> cancel(String id);
}
