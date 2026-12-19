import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

/// Searches the destinations already on the device: demo mode, and Supabase
/// mode without internet.
class DestinationSearchRepositoryLocal implements DestinationSearchRepository {
  DestinationSearchRepositoryLocal({required this._destinations});

  final DestinationRepository _destinations;

  @override
  Future<SearchPage> search(
    DestinationQuery query, {
    int offset = 0,
    bool offline = false,
  }) async {
    return _page(
      searchDestinations(
        _destinations.destinations,
        query: query.text,
        category: query.category,
        maxPrice: query.maxPrice ?? double.infinity,
        sort: query.sort,
      ),
      offset,
      offline,
    );
  }

  @override
  Future<List<Destination>> mapPlaces({
    String text = '',
    String category = allCategory,
  }) async => searchDestinations(
    _destinations.destinations,
    query: text,
    category: category,
  );

  @override
  Future<SearchPage> section(
    DestinationSection section, {
    String category = allCategory,
    UserLocation? from,
    List<String> viewed = const [],
    int offset = 0,
    bool offline = false,
  }) async => _page(
    destinationsIn(
      section,
      _destinations.destinations,
      category: category,
      from: from,
      viewed: viewed,
    ),
    offset,
    offline,
  );

  SearchPage _page(List<Destination> all, int offset, bool offline) {
    const size = DestinationSearchRepository.pageSize;
    return SearchPage(
      all.skip(offset).take(size).toList(),
      hasMore: offset + size < all.length,
      offline: offline,
    );
  }
}
