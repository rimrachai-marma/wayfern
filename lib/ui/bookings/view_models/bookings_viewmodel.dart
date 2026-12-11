import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

typedef BookingItem = ({Booking booking, Destination? destination});

class BookingsViewModel extends ViewModel {
  BookingsViewModel({
    required BookingRepository bookingRepository,
    required DestinationRepository destinationRepository,
  }) : _bookings = bookingRepository,
       _destinations = destinationRepository,
       super([bookingRepository]);

  final BookingRepository _bookings;
  final DestinationRepository _destinations;

  List<BookingItem> get items => [
    for (final booking in _bookings.bookings)
      (
        booking: booking,
        destination: _destinations.findById(booking.destinationId),
      ),
  ];

  Future<void> cancel(String id) => _bookings.cancel(id);
}
