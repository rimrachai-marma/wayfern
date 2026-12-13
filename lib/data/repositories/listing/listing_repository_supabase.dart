import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/listing.dart';

/// Reads the listings table and keeps a copy on the device. Nothing made up
/// is shown: with no table, no internet and no copy, the lists are empty.
class ListingRepositorySupabase implements ListingRepository {
  ListingRepositorySupabase({required this._supabase, required this._storage});

  static const _copyKey = 'savedListings';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  List<Listing> _listings = const [];

  @override
  List<Listing> get all => _listings;

  @override
  List<Listing> forDestination(String destinationId, ListingKind kind) => [
    for (final listing in _listings)
      if (listing.destinationId == destinationId && listing.kind == kind)
        listing,
  ];

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) _listings = _parse(jsonDecode(copy) as List<dynamic>);
    try {
      final rows = await _supabase.fetchListings().timeout(
        const Duration(seconds: 8),
      );
      _listings = _parse(rows);
      await _storage.setString(_copyKey, jsonEncode(rows));
    } on Exception catch (error) {
      debugPrint('Could not load listings: $error');
    }
  }

  List<Listing> _parse(List<dynamic> rows) => [
    for (final row in rows) Listing.fromJson(row as Map<String, dynamic>),
  ];
}
