import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/models/quote.dart';
import 'package:wayfern/domain/use_cases/room_capacity.dart';

final listingViewModelProvider = NotifierProvider.autoDispose
    .family<ListingViewModel, ListingBooking, Listing>(ListingViewModel.new);

/// What the user has chosen so far.
class ListingBooking {
  const ListingBooking({
    required this.listing,
    required this.checkIn,
    required this.checkOut,
    this.guests = 2,
    this.rooms = 1,
    this.isSaving = false,
  });

  final Listing listing;

  /// For an activity, the day it happens.
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final bool isSaving;

  /// Rooms the guests need. Only hotels have rooms.
  int get minRooms =>
      listing.isHotel ? roomsNeeded(guests, listing.maxGuestsPerRoom) : 1;

  /// The most guests the booking can hold.
  int get guestLimit => listing.isHotel
      ? [
          ListingViewModel.maxGuests,
          ListingViewModel.maxRooms * listing.maxGuestsPerRoom,
        ].reduce((a, b) => a < b ? a : b)
      : ListingViewModel.maxGuests;

  /// The last day. A package runs for several days; an activity is one day.
  DateTime get endDate => listing.isHotel
      ? checkOut
      : DateTime(checkIn.year, checkIn.month, checkIn.day + listing.days - 1);

  int get nights => DateTime.utc(
    checkOut.year,
    checkOut.month,
    checkOut.day,
  ).difference(DateTime.utc(checkIn.year, checkIn.month, checkIn.day)).inDays;

  /// The price breakdown of a hotel stay.
  Quote get quote => Quote(
    pricePerNight: listing.price,
    nights: nights,
    rooms: rooms,
    discountPercent: listing.discount,
  );

  double get total => listing.isHotel
      ? quote.total
      : listing.price * guests * (100 - listing.discount) / 100;

  ListingBooking copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    int? guests,
    int? rooms,
    bool? isSaving,
  }) => ListingBooking(
    listing: listing,
    checkIn: checkIn ?? this.checkIn,
    checkOut: checkOut ?? this.checkOut,
    guests: guests ?? this.guests,
    rooms: rooms ?? this.rooms,
    isSaving: isSaving ?? this.isSaving,
  );
}

class ListingViewModel extends Notifier<ListingBooking> {
  ListingViewModel(this.listing);

  static const maxGuests = 10;
  static const maxRooms = 5;

  final Listing listing;

  @override
  ListingBooking build() {
    final today = ref.watch(clockProvider)();
    return ListingBooking(
      listing: listing,
      checkIn: DateTime(today.year, today.month, today.day + 7),
      checkOut: DateTime(today.year, today.month, today.day + 10),
    );
  }

  /// Returns false when the stay is shorter than one night.
  bool setStay(DateTime checkIn, DateTime checkOut) {
    final next = state.copyWith(checkIn: checkIn, checkOut: checkOut);
    if (next.nights < 1) return false;
    state = next;
    return true;
  }

  void setDay(DateTime day) => state = state.copyWith(checkIn: day);

  /// More guests than the rooms hold adds rooms (hotels only).
  void setGuests(int value) {
    final guests = value.clamp(1, state.guestLimit);
    final needed = listing.isHotel
        ? roomsNeeded(guests, listing.maxGuestsPerRoom)
        : 1;
    state = state.copyWith(
      guests: guests,
      rooms: state.rooms < needed ? needed : state.rooms,
    );
  }

  /// Never fewer rooms than the guests need.
  void setRooms(int value) =>
      state = state.copyWith(rooms: value.clamp(state.minRooms, maxRooms));

  /// Returns false when the booking could not be saved.
  Future<bool> book() async {
    // Ignore repeat taps while saving.
    if (state.isSaving) return false;
    final booking = Booking(
      id: 'WF${ref.read(clockProvider)().microsecondsSinceEpoch}',
      destinationId: listing.destinationId,
      checkIn: state.checkIn,
      checkOut: state.endDate,
      guests: state.guests,
      rooms: listing.isHotel ? state.rooms : 0,
      total: state.total,
      listingName: listing.name,
      isActivity: listing.kind == ListingKind.activity,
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
