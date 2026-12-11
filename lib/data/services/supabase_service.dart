import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wayfern/config/environment.dart';

/// Thin wrapper around the Supabase client.
class SupabaseService {
  SupabaseService._(this._client);

  /// Returns null when Supabase is not configured or cannot start, in which
  /// case the app runs in demo mode.
  static Future<SupabaseService?> tryInitialize() async {
    if (!Environment.hasSupabase) return null;
    try {
      final supabase = await Supabase.initialize(
        url: Environment.supabaseUrl,
        publishableKey: Environment.supabaseAnonKey,
      );
      return SupabaseService._(supabase.client);
    } on Exception catch (error) {
      debugPrint('Supabase unavailable, using demo mode: $error');
      return null;
    }
  }

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp(
    String email,
    String password,
    Map<String, dynamic> data,
  ) => _client.auth.signUp(email: email, password: password, data: data);

  Future<void> resetPassword(String email) =>
      _client.auth.resetPasswordForEmail(email);

  Future<void> signOut() => _client.auth.signOut();

  Future<List<Map<String, dynamic>>> fetchDestinations() =>
      _client.from('destinations').select();

  /// The logged-in user's bookings, newest first. Row level security in the
  /// database keeps other people's rows out.
  Future<List<Map<String, dynamic>>> fetchBookings() =>
      _client.from('bookings').select().order('created_at', ascending: false);

  Future<void> insertBooking(Map<String, dynamic> row) =>
      _client.from('bookings').insert(row);

  Future<void> cancelBooking(String id) =>
      _client.from('bookings').update({'cancelled': true}).eq('id', id);

  /// The logged-in user's trips, newest first.
  Future<List<Map<String, dynamic>>> fetchTrips() =>
      _client.from('trips').select().order('created_at', ascending: false);

  /// "Upsert" adds the row, or updates it if it is already there.
  Future<void> upsertTrip(Map<String, dynamic> row) =>
      _client.from('trips').upsert(row, onConflict: 'user_id,id');

  Future<void> deleteTrip(String id) =>
      _client.from('trips').delete().eq('id', id);

  /// The destinations the logged-in user has saved, oldest first.
  Future<List<Map<String, dynamic>>> fetchFavorites() =>
      _client.from('favorites').select().order('created_at', ascending: true);

  /// Does nothing if it is already saved.
  Future<void> addFavorite(String destinationId) => _client
      .from('favorites')
      .upsert(
        {'destination_id': destinationId},
        onConflict: 'user_id,destination_id',
        ignoreDuplicates: true,
      );

  Future<void> removeFavorite(String destinationId) =>
      _client.from('favorites').delete().eq('destination_id', destinationId);

  /// Everyone's reviews, newest first.
  Future<List<Map<String, dynamic>>> fetchReviews() =>
      _client.from('reviews').select().order('updated_at', ascending: false);

  Future<void> upsertReview(Map<String, dynamic> row) =>
      _client.from('reviews').upsert(row, onConflict: 'user_id,destination_id');

  /// Row level security means this can only remove the user's own review.
  Future<void> deleteReview(String destinationId) =>
      _client.from('reviews').delete().eq('destination_id', destinationId);
}
