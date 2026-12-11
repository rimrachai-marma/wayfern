import 'dart:convert';

import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/booking.dart';

class BookingRepositoryLocal extends BookingRepository {
  static const _key = 'bookings';

  @override
  List<Booking> build() {
    final saved = ref.watch(localStorageServiceProvider).getStringList(_key);
    return List.unmodifiable([
      for (final entry in saved ?? <String>[])
        Booking.fromJson(jsonDecode(entry) as Map<String, dynamic>),
    ]);
  }

  @override
  Future<void> add(Booking booking) => _save([booking, ...state]);

  @override
  Future<void> cancel(String id) => _save([
    for (final booking in state)
      booking.id == id ? booking.copyWith(cancelled: true) : booking,
  ]);

  Future<void> _save(List<Booking> bookings) async {
    state = List.unmodifiable(bookings);
    await ref.read(localStorageServiceProvider).setStringList(_key, [
      for (final booking in bookings) jsonEncode(booking.toJson()),
    ]);
  }
}
