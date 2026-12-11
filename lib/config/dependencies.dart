import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/auth/auth_repository_local.dart';
import 'package:wayfern/data/repositories/auth/auth_repository_supabase.dart';
import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_supabase.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository_local.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository_local.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/repositories/location/location_repository_device.dart';
import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/data/repositories/notification/notification_repository_local.dart';
import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/data/repositories/settings/settings_repository_local.dart';
import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/ui/core/view_models/favorites_viewmodel.dart';

/// Dependency injection. Pass [supabase] to use the real backend.
List<SingleChildWidget> createDependencies({
  required LocalStorageService storage,
  SupabaseService? supabase,
  LocationService locationService = const LocationService(),
  GeocodingService geocodingService = const GeocodingService(),
}) {
  return [
    ChangeNotifierProvider<AuthRepository>(
      create: (_) => supabase == null
          ? AuthRepositoryLocal(storage: storage)
          : AuthRepositorySupabase(supabase: supabase, storage: storage),
    ),
    Provider<DestinationRepository>(
      create: (_) => supabase == null
          ? DestinationRepositoryLocal()
          : DestinationRepositorySupabase(supabase: supabase),
    ),
    Provider<SettingsRepository>(
      create: (_) => SettingsRepositoryLocal(storage: storage),
    ),
    ChangeNotifierProvider<BookingRepository>(
      create: (_) => BookingRepositoryLocal(storage: storage),
    ),
    ChangeNotifierProvider<FavoriteRepository>(
      create: (_) => FavoriteRepositoryLocal(storage: storage),
    ),
    ChangeNotifierProvider<HistoryRepository>(
      create: (_) => HistoryRepositoryLocal(storage: storage),
    ),
    ChangeNotifierProvider<LocationRepository>(
      create: (_) => LocationRepositoryDevice(
        locationService: locationService,
        geocodingService: geocodingService,
        storage: storage,
      ),
    ),
    ChangeNotifierProvider<NotificationRepository>(
      create: (_) => NotificationRepositoryLocal(),
    ),
    ChangeNotifierProvider<FavoritesViewModel>(
      create: (context) =>
          FavoritesViewModel(favoriteRepository: context.read()),
    ),
  ];
}
