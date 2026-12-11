import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/quote.dart';

final bookingViewModelProvider = NotifierProvider.autoDispose
    .family<BookingViewModel, BookingState, Destination>(BookingViewModel.new);

class BookingState {
  const BookingState({
    required this.destination,
    required this.checkIn,
    required this.checkOut,
    this.guests = 2,
    this.rooms = 1,
    this.coupon,
    this.isSaving = false,
  });

  final Destination destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final String? coupon;
  final bool isSaving;

  int get nights => _utcDay(checkOut).difference(_utcDay(checkIn)).inDays;

  Quote get quote => Quote(
    pricePerNight: destination.price,
    nights: nights,
    rooms: rooms,
    discountPercent: destination.discount,
    coupon: coupon,
  );

  BookingState copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    int? guests,
    int? rooms,
    String? coupon,
    bool? isSaving,
  }) => BookingState(
    destination: destination,
    checkIn: checkIn ?? this.checkIn,
    checkOut: checkOut ?? this.checkOut,
    guests: guests ?? this.guests,
    rooms: rooms ?? this.rooms,
    coupon: coupon ?? this.coupon,
    isSaving: isSaving ?? this.isSaving,
  );
}

class BookingViewModel extends Notifier<BookingState> {
  BookingViewModel(this.destination);

  static const maxGuests = 10;
  static const maxRooms = 5;

  final Destination destination;

  @override
  BookingState build() {
    final today = ref.watch(clockProvider)();
    // Day arithmetic through the constructor is safe across clock changes.
    return BookingState(
      destination: destination,
      checkIn: DateTime(today.year, today.month, today.day + 7),
      checkOut: DateTime(today.year, today.month, today.day + 10),
    );
  }

  /// Returns false when the range is shorter than one night.
  bool setDates(DateTime checkIn, DateTime checkOut) {
    if (!_utcDay(checkOut).isAfter(_utcDay(checkIn))) return false;
    state = state.copyWith(checkIn: checkIn, checkOut: checkOut);
    return true;
  }

  void setGuests(int value) =>
      state = state.copyWith(guests: value.clamp(1, maxGuests));

  void setRooms(int value) =>
      state = state.copyWith(rooms: value.clamp(1, maxRooms));

  /// Returns whether the code was accepted.
  bool applyCoupon(String code) {
    state = state.copyWith(coupon: code);
    return Quote.isValidCoupon(code);
  }

  /// Returns false when the booking could not be saved.
  Future<bool> confirm() async {
    // Ignore repeat taps while saving.
    if (state.isSaving) return false;
    final booking = Booking(
      id: 'WF${ref.read(clockProvider)().microsecondsSinceEpoch}',
      destinationId: destination.id,
      checkIn: state.checkIn,
      checkOut: state.checkOut,
      guests: state.guests,
      rooms: state.rooms,
      total: state.quote.total,
    );
    state = state.copyWith(isSaving: true);
    try {
      await ref.read(bookingRepositoryProvider.notifier).add(booking);
      return true;
    } on Exception {
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isSaving: false);
    }
  }
}

DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);
