import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

/// What to look for. [maxPrice] is null when any price will do.
typedef DestinationQuery = ({
  String text,
  String category,
  double? maxPrice,
  SortBy sort,
});

/// One page of search results.
class SearchPage {
  const SearchPage(this.results, {this.hasMore = false, this.offline = false});

  final List<Destination> results;

  /// Whether another page follows.
  final bool hasMore;

  /// True when the database could not be reached and these come from the copy
  /// on the device.
  final bool offline;
}

/// Searches the destinations, a page at a time.
abstract class DestinationSearchRepository {
  static const pageSize = 20;

  /// The results from [offset] on. Set [offline] to carry on in the copy on the
  /// device, after a page that came from it.
  Future<SearchPage> search(
    DestinationQuery query, {
    int offset = 0,
    bool offline = false,
  });

  /// Up to a couple of hundred places for the map, matching [text] and
  /// [category]. The map has no pages: it draws them all as pins.
  Future<List<Destination>> mapPlaces({
    String text = '',
    String category = allCategory,
  });

  /// The places of a home screen [section], best match first, from [offset]
  /// on. [from] is where the user is, and [viewed] the places looked at, most
  /// recent first. Nearby has nothing without [from].
  Future<SearchPage> section(
    DestinationSection section, {
    String category = allCategory,
    UserLocation? from,
    List<String> viewed = const [],
    int offset = 0,
    bool offline = false,
  });
}
