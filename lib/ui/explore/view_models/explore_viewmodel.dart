import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/country.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

final exploreViewModelProvider =
    NotifierProvider.autoDispose<ExploreViewModel, ExploreState>(
      ExploreViewModel.new,
    );

/// A country with a photo (from its first destination) and its place count.
typedef CountryInfo = ({String name, String imageUrl, int places});

typedef ExploreState = ({
  String category,
  List<CountryInfo> countries,
  List<Destination> popular,
  bool hasMore,
});

class ExploreViewModel extends Notifier<ExploreState> {
  static const pageSize = 20;

  @override
  ExploreState build() => _stateFor(allCategory, pageSize);

  /// A new category starts again from the first page.
  void selectCategory(String category) => state = _stateFor(category, pageSize);

  /// The destinations are already on the device, so this only shows more.
  void loadMore() =>
      state = _stateFor(state.category, state.popular.length + pageSize);

  ExploreState _stateFor(String category, int count) {
    final all = ref.read(destinationRepositoryProvider).destinations;
    final popular = searchDestinations(all, category: category);
    return (
      category: category,
      countries: _countries(all, ref.read(countryRepositoryProvider).countries),
      popular: popular.take(count).toList(),
      hasMore: popular.length > count,
    );
  }

  /// The countries table decides which countries show and in what order. With
  /// no table (or an empty one) they come from the destinations instead.
  /// Countries without a destination are left out: there would be nothing to
  /// open.
  List<CountryInfo> _countries(List<Destination> all, List<Country> chosen) {
    final byCountry = <String, List<Destination>>{};
    for (final destination in all) {
      byCountry.putIfAbsent(destination.country, () => []).add(destination);
    }
    if (chosen.isNotEmpty) {
      return [
        for (final country in chosen)
          if (byCountry[country.name] case final places?)
            (
              name: country.name,
              imageUrl: country.imageUrl ?? places.first.imageUrl,
              places: places.length,
            ),
      ];
    }
    final countries = [
      for (final entry in byCountry.entries)
        (
          name: entry.key,
          imageUrl: entry.value.first.imageUrl,
          places: entry.value.length,
        ),
    ];
    // Most places first, then alphabetical.
    countries.sort((a, b) {
      final byPlaces = b.places.compareTo(a.places);
      return byPlaces != 0 ? byPlaces : a.name.compareTo(b.name);
    });
    return countries;
  }
}
