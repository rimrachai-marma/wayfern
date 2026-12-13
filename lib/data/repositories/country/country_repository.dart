import 'package:wayfern/domain/models/country.dart';

/// The countries an admin chose to show, in the order they chose.
abstract class CountryRepository {
  /// Empty when there is no countries table (or it is empty): the app then
  /// works the list out from the destinations.
  List<Country> get countries;

  Future<void> load();
}
