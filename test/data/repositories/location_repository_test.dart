import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/location/location_repository_device.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_location_services.dart';

void main() {
  const tokyo = (lat: 35.68, lng: 139.69);

  test('uses the device position and its name', () async {
    final repository = LocationRepositoryDevice(
      locationService: FakeLocationService(tokyo),
      geocodingService: FakeGeocodingService('Tokyo, Japan'),
      storage: FakeLocalStorageService(),
    );

    expect(await repository.useDevice(), isTrue);
    expect(repository.location.label, 'Tokyo, Japan');
    expect(repository.location.lat, tokyo.lat);
  });

  test('keeps the fallback when permission is denied', () async {
    final repository = LocationRepositoryDevice(
      locationService: FakeLocationService(),
      geocodingService: FakeGeocodingService(),
      storage: FakeLocalStorageService(),
    );

    expect(await repository.useDevice(), isFalse);
    expect(repository.location, UserLocation.fallback);
    expect(repository.isLocating, isFalse);
  });

  test('keeps the position when its name is unknown', () async {
    final repository = LocationRepositoryDevice(
      locationService: FakeLocationService(tokyo),
      geocodingService: FakeGeocodingService(),
      storage: FakeLocalStorageService(),
    );

    await repository.refresh();

    expect(repository.location.label, 'Your location');
    expect(repository.location.lng, tokyo.lng);
  });

  const sylhet = UserLocation(lat: 24.89, lng: 91.87, label: 'Sylhet');

  LocationRepositoryDevice create(
    FakeLocalStorageService storage, [
    Coordinates? position,
  ]) => LocationRepositoryDevice(
    locationService: FakeLocationService(position),
    geocodingService: FakeGeocodingService('Tokyo, Japan'),
    storage: storage,
  );

  test('a chosen place survives a restart and is not overwritten', () async {
    final storage = FakeLocalStorageService();
    await create(storage).choose(sylhet);

    final restarted = create(storage, tokyo);
    await restarted.refresh();

    expect(restarted.isManual, isTrue);
    expect(restarted.location.label, 'Sylhet');
  });

  test('switching to the device location forgets the chosen place', () async {
    final storage = FakeLocalStorageService();
    final repository = create(storage, tokyo);
    await repository.choose(sylhet);

    await repository.useDevice();

    expect(repository.isManual, isFalse);
    expect(repository.location.label, 'Tokyo, Japan');
    expect(storage.values, isEmpty);
  });

  test('a slow device lookup does not replace a newer choice', () async {
    final repository = create(FakeLocalStorageService(), tokyo);

    final lookup = repository.useDevice();
    await repository.choose(sylhet);
    await lookup;

    expect(repository.location.label, 'Sylhet');
    expect(repository.isLocating, isFalse);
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
