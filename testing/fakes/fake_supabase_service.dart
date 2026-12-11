import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wayfern/data/services/supabase_service.dart';

/// Pretends to be the server, keeping its tables in memory.
class FakeSupabaseService extends Fake implements SupabaseService {
  final rows = <Map<String, dynamic>>[];
  final trips = <Map<String, dynamic>>[];
  final reviews = <Map<String, dynamic>>[];
  final favorites = <String>{};
  final destinations = <Map<String, dynamic>>[];
  bool offline = false;
  User? _user;

  @override
  User? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    _user = User(
      id: 'id-of-$email',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      email: email,
      createdAt: '2026-12-11T00:00:00Z',
    );
  }

  @override
  Future<void> signOut() async => _user = null;

  @override
  Future<List<Map<String, dynamic>>> fetchBookings() async {
    _checkOnline();
    return [
      for (final row in rows) {...row},
    ];
  }

  @override
  Future<void> insertBooking(Map<String, dynamic> row) async {
    _checkOnline();
    rows.insert(0, {...row});
  }

  @override
  Future<void> cancelBooking(String id) async {
    _checkOnline();
    rows.firstWhere((row) => row['id'] == id)['cancelled'] = true;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTrips() async {
    _checkOnline();
    return [
      for (final row in trips) {...row},
    ];
  }

  @override
  Future<void> upsertTrip(Map<String, dynamic> row) async {
    _checkOnline();
    final index = trips.indexWhere((t) => t['id'] == row['id']);
    if (index < 0) {
      trips.insert(0, {...row});
    } else {
      trips[index] = {...row};
    }
  }

  @override
  Future<void> deleteTrip(String id) async {
    _checkOnline();
    trips.removeWhere((t) => t['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchReviews() async {
    _checkOnline();
    return [
      for (final row in reviews) {...row},
    ];
  }

  @override
  Future<void> upsertReview(Map<String, dynamic> row) async {
    _checkOnline();
    reviews
      ..removeWhere((r) => _isMine(r, row['destination_id'] as String))
      ..insert(0, {...row, 'user_id': _user!.id});
  }

  @override
  Future<void> deleteReview(String destinationId) async {
    _checkOnline();
    reviews.removeWhere((r) => _isMine(r, destinationId));
  }

  bool _isMine(Map<String, dynamic> row, String destinationId) =>
      row['user_id'] == _user?.id && row['destination_id'] == destinationId;

  @override
  Future<List<Map<String, dynamic>>> fetchFavorites() async {
    _checkOnline();
    return [
      for (final id in favorites) {'destination_id': id},
    ];
  }

  @override
  Future<void> addFavorite(String destinationId) async {
    _checkOnline();
    favorites.add(destinationId);
  }

  @override
  Future<void> removeFavorite(String destinationId) async {
    _checkOnline();
    favorites.remove(destinationId);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchDestinations() async {
    _checkOnline();
    return [
      for (final row in destinations) {...row},
    ];
  }

  void _checkOnline() {
    if (offline) throw Exception('No internet');
  }
}
