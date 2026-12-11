import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/repositories/trip/trip_repository_local.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/trip.dart';

/// Keeps trips in the user's account. Guests keep them on the device, which is
/// what the parent class does.
///
/// A change shows at once and is saved on the device, then sent to the server.
/// If sending fails, it is sent again at the next change or app start.
class TripRepositorySupabase extends TripRepositoryLocal {
  static const _copyKey = 'accountTrips';

  /// Email of the logged-in user, or null for a guest.
  String? _owner;

  /// Ids of trips changed or deleted here that the server does not know yet.
  Set<String> _unsent = {};
  Set<String> _undeleted = {};

  /// Server work runs one piece at a time, in order.
  Future<void> _queue = Future.value();

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;

  @override
  List<Trip> build() {
    // Runs again whenever someone logs in or out.
    final owner = ref.watch(
      authRepositoryProvider.select((auth) => auth.account?.email),
    );
    _owner = owner;
    _unsent = {};
    _undeleted = {};
    if (owner == null) return super.build();
    final trips = _readCopy(owner);
    _enqueue(owner, download: true);
    return trips;
  }

  @override
  Future<void> save(Trip trip) async {
    final owner = _owner;
    if (owner == null) return super.save(trip);
    state = List.unmodifiable(
      state.any((t) => t.id == trip.id)
          ? [for (final t in state) t.id == trip.id ? trip : t]
          : [trip, ...state],
    );
    _unsent.add(trip.id);
    await _writeCopy(owner);
    await _enqueue(owner);
  }

  @override
  Future<void> delete(String id) async {
    final owner = _owner;
    if (owner == null) return super.delete(id);
    state = List.unmodifiable(state.where((t) => t.id != id));
    _unsent.remove(id);
    _undeleted.add(id);
    await _writeCopy(owner);
    await _enqueue(owner);
  }

  Future<void> _enqueue(String owner, {bool download = false}) =>
      _queue = _queue.then((_) => _sync(owner, download: download));

  Future<void> _sync(String owner, {required bool download}) async {
    // The user may have logged out while this was waiting its turn.
    if (owner != _owner) return;
    try {
      for (final id in [..._unsent]) {
        final trip = _find(id);
        if (trip == null) continue;
        await _supabase.upsertTrip(_toRow(trip));
        if (owner != _owner) return;
        // Keep it marked if it was edited again while being sent.
        if (identical(_find(id), trip)) _unsent.remove(id);
      }
      for (final id in [..._undeleted]) {
        await _supabase.deleteTrip(id);
        if (owner != _owner) return;
        _undeleted.remove(id);
      }
      if (download) {
        final rows = await _supabase.fetchTrips();
        if (owner != _owner) return;
        _merge(rows.map(_fromRow).toList());
      }
    } on Exception catch (error) {
      debugPrint('Could not sync trips: $error');
    }
    if (owner == _owner) await _writeCopy(owner);
  }

  /// Takes the server's list, keeping changes it has not received yet.
  void _merge(List<Trip> server) {
    final onServer = {for (final trip in server) trip.id};
    state = List.unmodifiable([
      for (final trip in state)
        if (_unsent.contains(trip.id) && !onServer.contains(trip.id)) trip,
      for (final trip in server)
        if (!_undeleted.contains(trip.id))
          _unsent.contains(trip.id) ? _find(trip.id) ?? trip : trip,
    ]);
  }

  Trip? _find(String id) => state.where((t) => t.id == id).firstOrNull;

  Future<void> _writeCopy(String owner) => ref
      .read(localStorageServiceProvider)
      .setString(
        _copyKey,
        jsonEncode({
          'owner': owner,
          'trips': [for (final trip in state) trip.toJson()],
          'unsent': [..._unsent],
          'undeleted': [..._undeleted],
        }),
      );

  List<Trip> _readCopy(String owner) {
    final text = ref.read(localStorageServiceProvider).getString(_copyKey);
    if (text == null) return const [];
    final copy = jsonDecode(text) as Map<String, dynamic>;
    // Never show one account's trips to another.
    if (copy['owner'] != owner) return const [];
    _unsent = {...(copy['unsent'] as List<dynamic>).cast<String>()};
    _undeleted = {...(copy['undeleted'] as List<dynamic>).cast<String>()};
    return List.unmodifiable([
      for (final entry in copy['trips'] as List<dynamic>)
        Trip.fromJson(entry as Map<String, dynamic>),
    ]);
  }

  // The database uses its own column names.
  Map<String, dynamic> _toRow(Trip trip) => {
    'id': trip.id,
    'name': trip.name,
    // 2026-12-18, with no time of day.
    'start_date': trip.start.toIso8601String().substring(0, 10),
    'days': trip.days,
  };

  Trip _fromRow(Map<String, dynamic> row) => Trip.fromJson({
    'id': row['id'],
    'name': row['name'],
    'start': row['start_date'],
    'days': row['days'],
  });
}
