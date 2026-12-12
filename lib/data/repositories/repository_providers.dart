import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/auth/auth_repository_local.dart';
import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_local.dart';
import 'package:wayfern/data/repositories/chat/chat_repository.dart';
import 'package:wayfern/data/repositories/chat/chat_repository_local.dart';
import 'package:wayfern/data/repositories/chat/chat_repository_supabase.dart';
import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/repositories/community/community_repository_local.dart';
import 'package:wayfern/data/repositories/community/community_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_supabase.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository_local.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository_local.dart';
import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/repositories/listing/listing_repository_local.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/repositories/location/location_repository_device.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_local.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_supabase.dart';
import 'package:wayfern/data/repositories/messages/message_read_repository.dart';
import 'package:wayfern/data/repositories/messages/message_read_repository_local.dart';
import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/data/repositories/notification/notification_repository_local.dart';
import 'package:wayfern/data/repositories/review/review_repository.dart';
import 'package:wayfern/data/repositories/review/review_repository_local.dart';
import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/data/repositories/settings/settings_repository_local.dart';
import 'package:wayfern/data/repositories/trip/trip_repository.dart';
import 'package:wayfern/data/repositories/trip/trip_repository_local.dart';
import 'package:wayfern/data/repositories/weather/weather_repository.dart';
import 'package:wayfern/data/repositories/weather/weather_repository_remote.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/app_notification.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/trip.dart';

/// Replaced with the Supabase version by createOverrides.
final authRepositoryProvider = NotifierProvider<AuthRepository, AuthState>(
  AuthRepositoryLocal.new,
);

// LEARNING EXAMPLE: to load destinations over REST, uncomment the two example
// files (see data/services/destination_api_service.dart), import them here, and
// replace the provider below with this one:
//
// final destinationRepositoryProvider = Provider<DestinationRepository>(
//   (_) => DestinationRepositoryRest(api: DestinationApiService()),
// );
final destinationRepositoryProvider = Provider<DestinationRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? DestinationRepositoryLocal()
      : DestinationRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
        );
});

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? CommunityRepositoryLocal()
      : CommunityRepositorySupabase(supabase: supabase);
});

final directMessageRepositoryProvider = Provider<DirectMessageRepository>((
  ref,
) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? DirectMessageRepositoryLocal()
      : DirectMessageRepositorySupabase(supabase: supabase);
});

final messageReadRepositoryProvider =
    NotifierProvider<MessageReadRepository, ReadMarks>(
      MessageReadRepositoryLocal.new,
    );

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? ChatRepositoryLocal()
      : ChatRepositorySupabase(supabase: supabase);
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) =>
      SettingsRepositoryLocal(storage: ref.watch(localStorageServiceProvider)),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepositoryRemote(service: ref.watch(weatherServiceProvider)),
);

final reviewRepositoryProvider = NotifierProvider<ReviewRepository, Reviews>(
  ReviewRepositoryLocal.new,
);

final tripRepositoryProvider = NotifierProvider<TripRepository, List<Trip>>(
  TripRepositoryLocal.new,
);

final listingRepositoryProvider = Provider<ListingRepository>(
  (_) => ListingRepositoryLocal(),
);

final bookingRepositoryProvider =
    NotifierProvider<BookingRepository, List<Booking>>(
      BookingRepositoryLocal.new,
    );

final favoriteRepositoryProvider =
    NotifierProvider<FavoriteRepository, Set<String>>(
      FavoriteRepositoryLocal.new,
    );

final historyRepositoryProvider = NotifierProvider<HistoryRepository, History>(
  HistoryRepositoryLocal.new,
);

final locationRepositoryProvider =
    NotifierProvider<LocationRepository, LocationState>(
      LocationRepositoryDevice.new,
    );

final notificationRepositoryProvider =
    NotifierProvider<NotificationRepository, List<AppNotification>>(
      NotificationRepositoryLocal.new,
    );
