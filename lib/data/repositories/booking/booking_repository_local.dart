import 'dart:convert';

import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/domain/models/booking.dart';

class BookingRepositoryLocal extends BookingRepository {
  BookingRepositoryLocal({required LocalStorageService storage})
    : _storage = storage,
      _bookings = [
        for (final entry in storage.getStringList(_key) ?? <String>[])
          Booking.fromJson(jsonDecode(entry) as Map<String, dynamic>),
      ];

  static const _key = 'bookings';

  final LocalStorageService _storage;
  List<Booking> _bookings;

  @override
  List<Booking> get bookings => List.unmodifiable(_bookings);

  @override
  Future<void> add(Booking booking) => _save([booking, ..._bookings]);

  @override
  Future<void> cancel(String id) => _save([
    for (final booking in _bookings)
      booking.id == id ? booking.copyWith(cancelled: true) : booking,
  ]);

  Future<void> _save(List<Booking> bookings) async {
    _bookings = bookings;
    notifyListeners();
    await _storage.setStringList(_key, [
      for (final booking in bookings) jsonEncode(booking.toJson()),
    ]);
  }
}
