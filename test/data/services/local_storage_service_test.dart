import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:wayfern/data/services/local_storage_service.dart';

void main() {
  // The fake storage used elsewhere accepts any key. The real one only allows
  // the keys it lists, and throws for anything else, which once froze the app
  // on its splash screen.
  test('the real storage allows the saved copies of the catalogue', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final storage = await SharedPreferencesStorageService.create();

    for (final key in [
      'savedDestinations',
      'savedDestinationCards',
      'savedCountries',
      'savedCategories',
      'savedListings',
      'savedOffers',
      'savedDestinationImages',
    ]) {
      expect(storage.getString(key), isNull);
      await storage.setString(key, '[]');
      expect(storage.getString(key), '[]');
    }
  });

  test('the real storage refuses a key that is not listed', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final storage = await SharedPreferencesStorageService.create();

    expect(() => storage.getString('notAKey'), throwsA(anything));
  });
}
