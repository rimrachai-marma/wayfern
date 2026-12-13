import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/country/country_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/country.dart';

/// Reads the countries table and keeps a copy on the device, like the
/// destinations do.
class CountryRepositorySupabase extends CountryRepository {
  CountryRepositorySupabase({required this._supabase, required this._storage});

  static const _copyKey = 'savedCountries';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  List<Country> _countries = const [];

  @override
  List<Country> get countries => _countries;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) _countries = _parse(jsonDecode(copy) as List<dynamic>);
    try {
      final rows = await _supabase.fetchCountries().timeout(
        const Duration(seconds: 8),
      );
      // An empty or missing table is a valid answer: it switches the list back
      // to the countries of the destinations.
      _countries = _parse(rows);
      await _storage.setString(_copyKey, jsonEncode(rows));
    } on Exception catch (error) {
      debugPrint('Could not load countries: $error');
    }
  }

  List<Country> _parse(List<dynamic> rows) => [
    for (final row in rows) Country.fromJson(row as Map<String, dynamic>),
  ];
}
