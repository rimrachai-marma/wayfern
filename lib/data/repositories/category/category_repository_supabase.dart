import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/category/category_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';

/// Reads the categories table and keeps a copy on the device.
class CategoryRepositorySupabase extends CategoryRepository {
  CategoryRepositorySupabase({required this._supabase, required this._storage});

  static const _copyKey = 'savedCategories';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  List<String> _names = const [];

  @override
  List<String> get names => _names;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) _names = _parse(jsonDecode(copy) as List<dynamic>);
    try {
      final rows = await _supabase.fetchCategories().timeout(
        const Duration(seconds: 8),
      );
      // An empty table is a valid answer: the built-in list is used instead.
      _names = _parse(rows);
      await _storage.setString(_copyKey, jsonEncode(rows));
    } on Exception catch (error) {
      debugPrint('Could not load categories: $error');
    }
  }

  List<String> _parse(List<dynamic> rows) => [
    for (final row in rows) (row as Map<String, dynamic>)['name'] as String,
  ];
}
