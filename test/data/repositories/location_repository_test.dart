import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_location_services.dart';

void main() {
  const tokyo = (lat: 35.68, lng: 139.69);
  const sylhet = UserLocation(lat: 24.89, lng: 91.87, label: 'Sylhet');

  ProviderContainer create({
    FakeLocalStorageService? storage,
    Coordinates? position,
    String? name,
  }) => ProviderContainer.test(
    overrides: createOverrides(
      storage: storage ?? FakeLocalStorageService(),
      locationService: FakeLocationService(position),
      geocodingService: FakeGeocodingService(name),
    ),
  );

  LocationRepository repositoryOf(ProviderContainer container) =>
      container.read(locationRepositoryProvider.notifier);

  LocationState stateOf(ProviderContainer container) =>
      container.read(locationRepositoryProvider);

  test('uses the device position and its name', () async {
    final app = create(position: tokyo, name: 'Tokyo, Japan');

    expect(await repositoryOf(app).useDevice(), isTrue);
    expect(stateOf(app).location?.label, 'Tokyo, Japan');
    expect(stateOf(app).location?.lat, tokyo.lat);
  });

  test('has no location when permission is denied', () async {
    final app = create();

    expect(await repositoryOf(app).useDevice(), isFalse);
    expect(stateOf(app).location, isNull);
    expect(stateOf(app).isUnavailable, isTrue);
    expect(stateOf(app).isLocating, isFalse);
  });

  test('keeps the position when its name is unknown', () async {
    final app = create(position: tokyo);

    await repositoryOf(app).refresh();

    expect(stateOf(app).location?.label, 'Your location');
    expect(stateOf(app).location?.lng, tokyo.lng);
  });

  test('a chosen place survives a restart and is not overwritten', () async {
    final storage = FakeLocalStorageService();
    await repositoryOf(create(storage: storage)).choose(sylhet);

    final restarted = create(storage: storage, position: tokyo);
    await repositoryOf(restarted).refresh();

    expect(stateOf(restarted).isManual, isTrue);
    expect(stateOf(restarted).location?.label, 'Sylhet');
  });

  test('switching to the device location forgets the chosen place', () async {
    final storage = FakeLocalStorageService();
    final app = create(storage: storage, position: tokyo, name: 'Tokyo, Japan');
    await repositoryOf(app).choose(sylhet);

    await repositoryOf(app).useDevice();

    expect(stateOf(app).isManual, isFalse);
    expect(stateOf(app).location?.label, 'Tokyo, Japan');
    expect(storage.values, isEmpty);
  });

  test('a slow device lookup does not replace a newer choice', () async {
    final app = create(position: tokyo);

    final lookup = repositoryOf(app).useDevice();
    await repositoryOf(app).choose(sylhet);
    await lookup;

    expect(stateOf(app).location?.label, 'Sylhet');
    expect(stateOf(app).isLocating, isFalse);
  });

  test('reads places from a search reply', () {
    final places = parsePlaces([
      {
        'name': 'Dhaka',
        'lat': '23.76',
        'lon': '90.39',
        'address': {'country': 'Bangladesh'},
      },
      {'name': 'Broken'},
    ]);

    expect(places.single.label, 'Dhaka, Bangladesh');
    expect(places.single.lat, 23.76);
  });

  test('reads city and country from the geocoder reply', () {
    expect(
      parsePlaceName({
        'address': {'town': 'Sylhet', 'country': 'Bangladesh'},
      }),
      'Sylhet, Bangladesh',
    );
    expect(parsePlaceName({'error': 'Unable to geocode'}), isNull);
  });
}
