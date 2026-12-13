import 'package:wayfern/data/repositories/country/country_repository.dart';
import 'package:wayfern/domain/models/country.dart';

/// Demo mode has no countries table.
class CountryRepositoryLocal extends CountryRepository {
  @override
  List<Country> get countries => const [];

  @override
  Future<void> load() async {}
}
