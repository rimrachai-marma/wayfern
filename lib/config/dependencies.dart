import 'package:flutter_riverpod/misc.dart';
import 'package:wayfern/data/repositories/auth/auth_repository_supabase.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_supabase.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository_supabase.dart';
import 'package:wayfern/data/repositories/notification/notification_repository_supabase.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/repositories/review/review_repository_supabase.dart';
import 'package:wayfern/data/repositories/trip/trip_repository_supabase.dart';
import 'package:wayfern/data/services/connectivity_service.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/data/services/weather_service.dart';

/// What to plug into the ProviderScope. Pass [supabase] to use the real backend.
List<Override> createOverrides({
  required LocalStorageService storage,
  SupabaseService? supabase,
  LocationService? locationService,
  GeocodingService? geocodingService,
  WeatherService? weatherService,
  ConnectivityService? connectivityService,
}) {
  return [
    localStorageServiceProvider.overrideWithValue(storage),
    if (connectivityService != null)
      connectivityServiceProvider.overrideWithValue(connectivityService),
    if (supabase != null) ...[
      supabaseServiceProvider.overrideWithValue(supabase),
      authRepositoryProvider.overrideWith(AuthRepositorySupabase.new),
      bookingRepositoryProvider.overrideWith(BookingRepositorySupabase.new),
      tripRepositoryProvider.overrideWith(TripRepositorySupabase.new),
      reviewRepositoryProvider.overrideWith(ReviewRepositorySupabase.new),
      favoriteRepositoryProvider.overrideWith(FavoriteRepositorySupabase.new),
      notificationRepositoryProvider.overrideWith(
        NotificationRepositorySupabase.new,
      ),
    ],
    if (locationService != null)
      locationServiceProvider.overrideWithValue(locationService),
    if (geocodingService != null)
      geocodingServiceProvider.overrideWithValue(geocodingService),
    if (weatherService != null)
      weatherServiceProvider.overrideWithValue(weatherService),
  ];
}
