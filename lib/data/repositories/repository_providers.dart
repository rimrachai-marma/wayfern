import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/auth/auth_repository_local.dart';
import 'package:wayfern/data/repositories/booking/booking_repository.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_local.dart';
import 'package:wayfern/data/repositories/category/category_repository.dart';
import 'package:wayfern/data/repositories/category/category_repository_local.dart';
import 'package:wayfern/data/repositories/category/category_repository_supabase.dart';
import 'package:wayfern/data/repositories/chat/chat_repository.dart';
import 'package:wayfern/data/repositories/chat/chat_repository_local.dart';
import 'package:wayfern/data/repositories/chat/chat_repository_supabase.dart';
import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/repositories/community/community_repository_local.dart';
import 'package:wayfern/data/repositories/community/community_repository_supabase.dart';
import 'package:wayfern/data/repositories/country/country_repository.dart';
import 'package:wayfern/data/repositories/country/country_repository_local.dart';
import 'package:wayfern/data/repositories/country/country_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_revision.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_snapshot.dart';
import 'package:wayfern/data/repositories/destination/imaged_destination_repository.dart';
import 'package:wayfern/data/repositories/destination/priced_destination_repository.dart';
import 'package:wayfern/data/repositories/destination/rated_destination_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository_local.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository_local.dart';
import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/repositories/listing/listing_repository_local.dart';
import 'package:wayfern/data/repositories/listing/listing_repository_supabase.dart';
import 'package:wayfern/data/repositories/listing/offered_listing_repository.dart';
import 'package:wayfern/data/repositories/live/live_repository.dart';
import 'package:wayfern/data/repositories/live/live_repository_local.dart';
import 'package:wayfern/data/repositories/live/live_repository_supabase.dart';
import 'package:wayfern/data/repositories/location/location_repository.dart';
import 'package:wayfern/data/repositories/location/location_repository_device.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_local.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_supabase.dart';
import 'package:wayfern/data/repositories/messages/message_read_repository.dart';
import 'package:wayfern/data/repositories/messages/message_read_repository_local.dart';
import 'package:wayfern/data/repositories/notification/notification_repository.dart';
import 'package:wayfern/data/repositories/notification/notification_repository_local.dart';
import 'package:wayfern/data/repositories/offer/offer_repository.dart';
import 'package:wayfern/data/repositories/offer/offer_repository_local.dart';
import 'package:wayfern/data/repositories/offer/offer_repository_supabase.dart';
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
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/domain/models/trip.dart';

/// Replaced with the Supabase version by createOverrides.
final authRepositoryProvider = NotifierProvider<AuthRepository, AuthState>(
  AuthRepositoryLocal.new,
);

// LEARNING EXAMPLE: to load destinations over REST, uncomment the two example
// files (see data/services/destination_api_service.dart), import them here, and
// replace the provider below with this one:
//
// final catalogueRepositoryProvider = Provider<DestinationRepository>(
//   (_) => DestinationRepositoryRest(api: DestinationApiService()),
// );
/// Where the destinations come from, before ratings are worked out.
final catalogueRepositoryProvider = Provider<DestinationRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? DestinationRepositoryLocal()
      : DestinationRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
          // Places that arrived after the start: redraw what shows them.
          onChanged: () {
            if (ref.mounted) {
              ref.read(destinationRevisionProvider.notifier).bump();
            }
          },
        );
});

final destinationImageRepositoryProvider = Provider<DestinationImageRepository>(
  (ref) {
    final supabase = ref.watch(supabaseServiceProvider);
    return supabase == null
        ? DestinationImageRepositoryLocal()
        : DestinationImageRepositorySupabase(
            supabase: supabase,
            storage: ref.watch(localStorageServiceProvider),
          );
  },
);

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? CategoryRepositoryLocal()
      : CategoryRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
        );
});

/// The filter chips, "All" first. From the categories table, or the built-in
/// list when there is none.
final categoriesProvider = Provider<List<String>>((ref) {
  final names = ref.watch(categoryRepositoryProvider).names;
  return [allCategory, ...(names.isEmpty ? defaultCategories : names)];
});

final countryRepositoryProvider = Provider<CountryRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? CountryRepositoryLocal()
      : CountryRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
        );
});

/// The destinations the screens use.
///
/// With the database, each one arrives with its rating, "from" price, offer and
/// photos already worked out, and after the user writes or removes a review the
/// place is fetched again to get its new rating. Without it (demo mode) the
/// numbers are worked out here from the sample listings and reviews, so they
/// change as soon as someone writes a review.
final destinationRepositoryProvider = Provider<DestinationRepository>((ref) {
  if (ref.watch(supabaseServiceProvider) != null) {
    final catalogue = ref.watch(catalogueRepositoryProvider);
    ref.watch(destinationRevisionProvider);
    ref.listen(reviewRepositoryProvider.select((reviews) => reviews.mine), (
      before,
      after,
    ) {
      String key(Review r) => '${r.destinationId}|${r.rating}|${r.comment}';
      final was = {...?before?.map(key)};
      final now = {...after.map(key)};
      final changed = was.union(now).difference(was.intersection(now));
      for (final id in {for (final k in changed) k.split('|').first}) {
        unawaited(
          catalogue.refresh(id).then((_) {
            if (ref.mounted) {
              ref.read(destinationRevisionProvider.notifier).bump();
            }
          }),
        );
      }
    });
    return DestinationSnapshot(catalogue);
  }
  final reviews = ref.watch(reviewRepositoryProvider);
  return RatedDestinationRepository(
    PricedDestinationRepository(
      ImagedDestinationRepository(
        ref.watch(catalogueRepositoryProvider),
        ref.watch(destinationImageRepositoryProvider),
      ),
      ref.watch(listingRepositoryProvider),
    ),
    [...reviews.mine, ...reviews.others],
    // Made-up reviews only count in demo mode.
    countSamples: ref.watch(supabaseServiceProvider) == null,
  );
});

/// Search runs in the database, and on the device's copy without it.
final destinationSearchRepositoryProvider =
    Provider<DestinationSearchRepository>((ref) {
      final local = DestinationSearchRepositoryLocal(
        destinations: ref.watch(destinationRepositoryProvider),
      );
      final supabase = ref.watch(supabaseServiceProvider);
      return supabase == null
          ? local
          : DestinationSearchRepositorySupabase(
              supabase: supabase,
              fallback: local,
              remember: ref.watch(catalogueRepositoryProvider).remember,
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

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? LiveRepositoryLocal()
      : LiveRepositorySupabase(supabase: supabase);
});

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

final _storedListingsProvider = Provider<ListingRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? ListingRepositoryLocal()
      : ListingRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
        );
});

final offerRepositoryProvider = Provider<OfferRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return supabase == null
      ? OfferRepositoryLocal()
      : OfferRepositorySupabase(
          supabase: supabase,
          storage: ref.watch(localStorageServiceProvider),
        );
});

/// The listings the screens use. Each one carries the best offer that is
/// running today, so a sale is set once in the offers table.
final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  final catalogue = ref.watch(catalogueRepositoryProvider);
  return OfferedListingRepository(
    inner: ref.watch(_storedListingsProvider),
    offers: ref.watch(offerRepositoryProvider),
    countryOf: (id) => catalogue.findById(id)?.country,
    clock: ref.watch(clockProvider),
  );
});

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
