import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/country/country_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/country.dart';
import 'package:wayfern/ui/explore/view_models/explore_viewmodel.dart';

import '../../testing/fakes/fake_local_storage_service.dart';

class _Countries extends CountryRepository {
  _Countries(this.countries);

  @override
  final List<Country> countries;

  @override
  Future<void> load() async {}
}

void main() {
  List<CountryInfo> countriesFor(List<Country> table) {
    final container = ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(
          FakeLocalStorageService(),
        ),
        countryRepositoryProvider.overrideWithValue(_Countries(table)),
      ],
    );
    addTearDown(container.dispose);
    return container.read(exploreViewModelProvider).countries;
  }

  test('without a countries table they come from the destinations', () {
    final countries = countriesFor(const []);

    // France has the most sample places, so it comes first.
    expect(countries.first.name, 'France');
    expect(countries.first.places, greaterThan(1));
  });

  test('the table decides which countries show, and their order', () {
    final countries = countriesFor(const [
      Country(name: 'Peru', imageUrl: 'https://example.com/peru.jpg'),
      Country(name: 'Japan', imageUrl: null, sortOrder: 1),
    ]);

    expect(countries.map((c) => c.name), ['Peru', 'Japan']);
    expect(countries.first.imageUrl, 'https://example.com/peru.jpg');
    // No photo chosen: the first destination's photo is used.
    expect(countries.last.imageUrl, startsWith('http'));
  });

  test('a country with no destinations yet is left out', () {
    final countries = countriesFor(const [
      Country(name: 'Atlantis', imageUrl: null),
      Country(name: 'Peru', imageUrl: null),
    ]);

    expect(countries.map((c) => c.name), ['Peru']);
  });
}
