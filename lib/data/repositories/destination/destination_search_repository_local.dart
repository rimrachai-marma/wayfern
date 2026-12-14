import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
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
    final all = searchDestinations(
      _destinations.destinations,
      query: query.text,
      category: query.category,
      maxPrice: query.maxPrice ?? double.infinity,
      sort: query.sort,
    );
    return SearchPage(
      all.skip(offset).take(DestinationSearchRepository.pageSize).toList(),
      hasMore: offset + DestinationSearchRepository.pageSize < all.length,
      offline: offline,
    );
  }
}
