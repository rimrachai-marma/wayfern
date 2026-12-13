import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/services/destination_row.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination.dart';

/// Reads from Supabase and keeps a copy on the device. Without internet it
/// shows that copy, or the samples if there is none yet.
class DestinationRepositorySupabase extends DestinationRepository {
  DestinationRepositorySupabase({
    required this._supabase,
    required this._storage,
  });

  static const _copyKey = 'savedDestinations';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  List<Destination> _destinations = sampleDestinations;

  @override
  List<Destination> get destinations => _destinations;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) {
      _destinations = _parse(jsonDecode(copy) as List<dynamic>);
    }
    try {
      final rows = (await _supabase.fetchDestinations().timeout(
        // A weak connection should not hold up the start of the app.
        const Duration(seconds: 8),
      )).map(flattenDestinationRow).toList();
      if (rows.isNotEmpty) {
        _destinations = _parse(rows);
        await _storage.setString(_copyKey, jsonEncode(rows));
      }
    } on Exception catch (error) {
      debugPrint('Could not load destinations: $error');
    }
  }

  List<Destination> _parse(List<dynamic> rows) => [
    for (final row in rows) Destination.fromJson(row as Map<String, dynamic>),
  ];
}
