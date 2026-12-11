import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wayfern/data/services/supabase_service.dart';

/// Pretends to be the server, keeping bookings in memory.
class FakeSupabaseService extends Fake implements SupabaseService {
  final rows = <Map<String, dynamic>>[];
  bool offline = false;
  User? _user;

  @override
  User? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    _user = User(
      id: 'user-1',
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

  void _checkOnline() {
    if (offline) throw Exception('No internet');
  }
}
