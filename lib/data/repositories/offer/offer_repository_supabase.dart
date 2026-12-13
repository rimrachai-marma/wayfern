import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/offer/offer_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/offer.dart';

/// Reads the offers table and keeps a copy on the device. Nothing made up is
/// shown: with no table, no internet and no copy, there are no offers.
class OfferRepositorySupabase extends OfferRepository {
  OfferRepositorySupabase({required this._supabase, required this._storage});

  static const _copyKey = 'savedOffers';

  final SupabaseService _supabase;
  final LocalStorageService _storage;
  List<Offer> _offers = const [];

  @override
  List<Offer> get offers => _offers;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy != null) _offers = _parse(jsonDecode(copy) as List<dynamic>);
    try {
      final rows = await _supabase.fetchOffers().timeout(
        const Duration(seconds: 8),
      );
      _offers = _parse(rows);
      await _storage.setString(_copyKey, jsonEncode(rows));
    } on Exception catch (error) {
      debugPrint('Could not load offers: $error');
    }
  }

  List<Offer> _parse(List<dynamic> rows) => List.unmodifiable([
    for (final row in rows) Offer.fromJson(row as Map<String, dynamic>),
  ]);
}
