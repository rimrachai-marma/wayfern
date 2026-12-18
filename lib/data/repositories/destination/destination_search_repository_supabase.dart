import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/destination_image.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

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

  @override
  Future<SearchPage> section(
    DestinationSection section, {
    String category = allCategory,
    UserLocation? from,
    List<String> viewed = const [],
    int offset = 0,
    bool offline = false,
  }) async {
    // Nearby is measured from the user: with no location there is nothing.
    if (section == DestinationSection.nearby && from == null) {
      return const SearchPage([]);
    }
    if (offline) {
      return _fallback.section(
        section,
        category: category,
        from: from,
        viewed: viewed,
        offset: offset,
        offline: true,
      );
    }
    const size = DestinationSearchRepository.pageSize;
    try {
      // One extra row shows whether another page follows.
      final rows = await _supabase
          .searchDestinations(
            text: '',
            category: category,
            sort: switch (section) {
              DestinationSection.nearby => 'distance',
              DestinationSection.recommended => 'recommended',
              DestinationSection.favorites => 'popularity',
            },
            limit: size + 1,
            offset: offset,
            from: from,
            viewed: viewed,
            onlyReviewed: section == DestinationSection.favorites,
          )
          .timeout(const Duration(seconds: 8));
      final places = [for (final row in rows) _destination(row)];
      if (section == DestinationSection.nearby) {
        return _nearby(places, from!, offset);
      }
      return SearchPage(
        places.take(size).toList(),
        hasMore: places.length > size,
      );
    } on Exception catch (error) {
      // As in search: only a first page changes over to the device's copy.
      if (offset > 0) rethrow;
      debugPrint('Could not load the section from the database: $error');
      return _fallback.section(
        section,
        category: category,
        from: from,
        viewed: viewed,
        offline: true,
      );
    }
  }

  /// The places come nearest first. They stop where the radius ends, and when
  /// not even the nearest is inside it, the closest few are shown instead.
  SearchPage _nearby(List<Destination> places, UserLocation from, int offset) {
    const size = DestinationSearchRepository.pageSize;
    const distance = Distance();
    final origin = LatLng(from.lat, from.lng);
    final outside = places.indexWhere(
      (d) => distance(origin, LatLng(d.lat, d.lng)) / 1000 > nearbyRadiusKm,
    );
    if (outside == -1) {
      return SearchPage(
        places.take(size).toList(),
        hasMore: places.length > size,
      );
    }
    if (outside == 0 && offset == 0) {
      return SearchPage(places.take(closestCount).toList());
    }
    return SearchPage(places.take(outside < size ? outside : size).toList());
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
