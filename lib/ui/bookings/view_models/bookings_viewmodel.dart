import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/destination.dart';

typedef BookingItem = ({Booking booking, Destination? destination});

final bookingsViewModelProvider =
    NotifierProvider.autoDispose<BookingsViewModel, List<BookingItem>>(
      BookingsViewModel.new,
    );

class BookingsViewModel extends Notifier<List<BookingItem>> {
  @override
  List<BookingItem> build() {
    final destinations = ref.watch(destinationRepositoryProvider);
    return [
      for (final booking in ref.watch(bookingRepositoryProvider))
        (
          booking: booking,
          destination: destinations.findById(booking.destinationId),
        ),
    ];
  }

  /// Returns false when the change could not be saved.
  Future<bool> cancel(String id) async {
    try {
      await ref.read(bookingRepositoryProvider.notifier).cancel(id);
      return true;
    } on Exception {
      return false;
    }
  }
}
