import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination.dart';

/// Reads from Supabase and falls back to the samples when that fails or the
/// table is empty.
class DestinationRepositorySupabase extends DestinationRepository {
  DestinationRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;
  List<Destination> _destinations = sampleDestinations;

  @override
  List<Destination> get destinations => _destinations;

  @override
  Future<void> load() async {
    try {
      final rows = await _supabase.fetchDestinations();
      if (rows.isNotEmpty) {
        _destinations = rows.map(Destination.fromJson).toList();
      }
    } on Exception catch (error) {
      debugPrint('Could not load destinations: $error');
    }
  }
}
