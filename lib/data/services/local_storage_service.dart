import 'package:shared_preferences/shared_preferences.dart';

/// Key-value storage on the device.
abstract class LocalStorageService {
  bool? getBool(String key);
  String? getString(String key);
  List<String>? getStringList(String key);
  Future<void> setBool(String key, {required bool value});
  Future<void> setString(String key, String value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPreferencesStorageService implements LocalStorageService {
  SharedPreferencesStorageService._(this._preferences);

  static Future<SharedPreferencesStorageService> create() async {
    return SharedPreferencesStorageService._(
      await SharedPreferencesWithCache.create(
        // Only read our own keys. On web, reading everything also picks up
        // data in other formats and fails.
        cacheOptions: const SharedPreferencesWithCacheOptions(allowList: _keys),
      ),
    );
  }

  /// Every key the app stores. Add new ones here.
  static const _keys = {
    'onboardingDone',
    'savedDestinations',
    'savedDestinationCards',
    'savedCountries',
    'savedCategories',
    'savedListings',
    'savedOffers',
    'savedDestinationImages',
    'name',
    'email',
    'isGuest',
    'favorites',
    'accountFavorites',
    'recentlyViewed',
    'recentSearches',
    'bookings',
    'accountBookings',
    'manualLocation',
    'themeMode',
    'appLock',
    'reviews',
    'trips',
    'accountTrips',
    'messageReads',
  };

  final SharedPreferencesWithCache _preferences;

  @override
  bool? getBool(String key) => _preferences.getBool(key);

  @override
  String? getString(String key) => _preferences.getString(key);

  @override
  List<String>? getStringList(String key) => _preferences.getStringList(key);

  @override
  Future<void> setBool(String key, {required bool value}) =>
      _preferences.setBool(key, value);

  @override
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _preferences.setStringList(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
