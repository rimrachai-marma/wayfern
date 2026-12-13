import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination_image.dart';

/// Reads the destination_images table and keeps a copy on the device. Nothing
/// made up is shown: with no table, no internet and no copy, there are no
/// photos.
class DestinationImageRepositorySupabase extends DestinationImageRepository {
  DestinationImageRepositorySupabase({
    required this._supabase,
    required this._storage,
  });

  static const _copyKey = 'savedDestinationImages';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  Map<String, List<DestinationImage>> _byDestination = const {};

  @override
  Map<String, List<DestinationImage>> get byDestination => _byDestination;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) _byDestination = _group(jsonDecode(copy) as List);
    try {
      final rows = await _supabase.fetchDestinationImages().timeout(
        const Duration(seconds: 8),
      );
      _byDestination = _group(rows);
      await _storage.setString(_copyKey, jsonEncode(rows));
    } on Exception catch (error) {
      debugPrint('Could not load destination photos: $error');
    }
  }

  /// Rows arrive in display order, so each list keeps it.
  Map<String, List<DestinationImage>> _group(List<dynamic> rows) {
    final grouped = <String, List<DestinationImage>>{};
    for (final row in rows) {
      final map = row as Map<String, dynamic>;
      (grouped[map['destination_id'] as String] ??= []).add(
        DestinationImage.fromJson(map),
      );
    }
    return Map.unmodifiable(grouped);
  }
}
