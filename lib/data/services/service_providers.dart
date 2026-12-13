import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/services/biometric_service.dart';
import 'package:wayfern/data/services/connectivity_service.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/data/services/map_service.dart';
import 'package:wayfern/data/services/photo_picker_service.dart';
import 'package:wayfern/data/services/push_registration.dart';
import 'package:wayfern/data/services/push_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/data/services/weather_service.dart';

/// Storage has to be opened before the app starts, so it is always overridden.
final localStorageServiceProvider = Provider<LocalStorageService>(
  (_) => throw UnimplementedError('Override this with createOverrides'),
);

/// Null in demo mode.
final supabaseServiceProvider = Provider<SupabaseService?>((_) => null);

final locationServiceProvider = Provider<LocationService>(
  (_) => const LocationService(),
);

final mapServiceProvider = Provider<MapService>((_) => const MapService());

final geocodingServiceProvider = Provider<GeocodingService>(
  (_) => const GeocodingService(),
);

final weatherServiceProvider = Provider<WeatherService>(
  (_) => const WeatherService(),
);

/// Null in tests, which count as online. The app passes the real one in.
final connectivityServiceProvider = Provider<ConnectivityService?>((_) => null);

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (_) => const PhotoPickerService(),
);

final biometricServiceProvider = Provider<BiometricService>(
  (_) => const BiometricService(),
);

final pushServiceProvider = Provider<PushService>((_) => const PushService());

final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  final registration = PushRegistration(
    push: ref.watch(pushServiceProvider),
    supabase: ref.watch(supabaseServiceProvider),
  );
  ref.onDispose(registration.dispose);
  return registration;
});

/// The current time, replaceable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
