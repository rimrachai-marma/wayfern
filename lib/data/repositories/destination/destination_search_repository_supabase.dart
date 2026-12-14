import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/destination_image.dart';

/// Lets the database filter, sort and cut the results into pages (the
/// `search_destinations` function in supabase/destination_images.sql), so the
/// app does not have to hold every place to search them.
class DestinationSearchRepositorySupabase
    implements DestinationSearchRepository {
  DestinationSearchRepositorySupabase({
    required this._supabase,
    required this._fallback,
  });

  final SupabaseService _supabase;

  /// Used when the database cannot be reached.
  final DestinationSearchRepository _fallback;

  @override
  Future<SearchPage> search(
    DestinationQuery query, {
    int offset = 0,
    bool offline = false,
  }) async {
    if (offline) {
      return _fallback.search(query, offset: offset, offline: true);
    }
    const size = DestinationSearchRepository.pageSize;
    try {
      // One extra row shows whether another page follows.
      final rows = await _supabase
          .searchDestinations(
            text: query.text,
            category: query.category,
            maxPrice: query.maxPrice,
            sort: query.sort.name,
            limit: size + 1,
            offset: offset,
          )
          .timeout(const Duration(seconds: 8));
      return SearchPage([
        for (final row in rows.take(size)) _destination(row),
      ], hasMore: rows.length > size);
    } on Exception catch (error) {
      // Only a new search changes over to the copy on the device: a later page
      // from there would not follow on from the ones shown.
      if (offset > 0) rethrow;
      debugPrint('Could not search the database: $error');
      return _fallback.search(query, offline: true);
    }
  }

  Destination _destination(Map<String, dynamic> row) =>
      Destination.fromJson(row)
          .withImages([
            for (final photo in row['photos'] as List<dynamic>? ?? const [])
              DestinationImage.fromJson(photo as Map<String, dynamic>),
          ])
          .withStay(
            price: (row['price'] as num).toInt(),
            discount: (row['discount'] as num).toInt(),
            priceAfterOffer: (row['price_after_offer'] as num).toDouble(),
          );
}
