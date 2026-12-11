import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_local.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/booking.dart';

/// Keeps bookings in the user's account. Guests keep them on the device, which
/// is what the parent class does.
///
/// A copy of the account's bookings is saved on the device too, so they still
/// show without internet.
class BookingRepositorySupabase extends BookingRepositoryLocal {
  static const _copyKey = 'accountBookings';

  /// Email of the logged-in user, or null for a guest.
  String? _owner;
  Future<void> _loading = Future.value();

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;

  @override
  List<Booking> build() {
    // Runs again whenever someone logs in or out.
    final owner = ref.watch(
      authRepositoryProvider.select((auth) => auth.account?.email),
    );
    _owner = owner;
    if (owner == null) return super.build();
    _loading = _load(owner);
    return _savedCopy(owner);
  }

  @override
  Future<void> add(Booking booking) async {
    final owner = _owner;
    if (owner == null) return super.add(booking);
    // Let the first download finish, so it cannot overwrite this booking.
    await _loading;
    await _supabase.insertBooking(_toRow(booking));
    await _show(owner, [booking, ...state]);
  }

  @override
  Future<void> cancel(String id) async {
    final owner = _owner;
    if (owner == null) return super.cancel(id);
    await _loading;
    await _supabase.cancelBooking(id);
    await _show(owner, [
      for (final booking in state)
        booking.id == id ? booking.copyWith(cancelled: true) : booking,
    ]);
  }

  Future<void> _load(String owner) async {
    try {
      final rows = await _supabase.fetchBookings();
      await _show(owner, [for (final row in rows) _fromRow(row)]);
    } on Exception catch (error) {
      debugPrint('Could not load bookings: $error');
    }
  }

  Future<void> _show(String owner, List<Booking> bookings) async {
    // The user may have logged out while we were waiting.
    if (owner != _owner) return;
    state = List.unmodifiable(bookings);
    await ref
        .read(localStorageServiceProvider)
        .setString(
          _copyKey,
          jsonEncode({
            'owner': owner,
            'bookings': [for (final booking in bookings) booking.toJson()],
          }),
        );
  }

  List<Booking> _savedCopy(String owner) {
    final text = ref.read(localStorageServiceProvider).getString(_copyKey);
    if (text == null) return const [];
    final copy = jsonDecode(text) as Map<String, dynamic>;
    // Never show one account's bookings to another.
    if (copy['owner'] != owner) return const [];
    return List.unmodifiable([
      for (final entry in copy['bookings'] as List<dynamic>)
        Booking.fromJson(entry as Map<String, dynamic>),
    ]);
  }

  // The database uses snake_case column names.
  Map<String, dynamic> _toRow(Booking booking) => {
    'id': booking.id,
    'destination_id': booking.destinationId,
    'check_in': _date(booking.checkIn),
    'check_out': _date(booking.checkOut),
    'guests': booking.guests,
    'rooms': booking.rooms,
    'total': booking.total,
    'cancelled': booking.cancelled,
    'listing_name': booking.listingName,
    'is_activity': booking.isActivity,
  };

  Booking _fromRow(Map<String, dynamic> row) => Booking(
    id: row['id'] as String,
    destinationId: row['destination_id'] as String,
    checkIn: DateTime.parse(row['check_in'] as String),
    checkOut: DateTime.parse(row['check_out'] as String),
    guests: row['guests'] as int,
    rooms: row['rooms'] as int,
    total: (row['total'] as num).toDouble(),
    cancelled: row['cancelled'] as bool,
    listingName: row['listing_name'] as String?,
    isActivity: row['is_activity'] as bool,
  );

  /// 2026-12-18, with no time of day.
  String _date(DateTime day) => day.toIso8601String().substring(0, 10);
}
