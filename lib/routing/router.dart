import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/auth/widgets/auth_screen.dart';
import 'package:wayfern/ui/bookings/widgets/bookings_screen.dart';
import 'package:wayfern/ui/chat/widgets/chat_screen.dart';
import 'package:wayfern/ui/community/widgets/community_screen.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/details/widgets/details_screen.dart';
import 'package:wayfern/ui/details/widgets/reviews_screen.dart';
import 'package:wayfern/ui/explore/widgets/explore_screen.dart';
import 'package:wayfern/ui/home/widgets/home_screen.dart';
import 'package:wayfern/ui/map/widgets/map_screen.dart';
import 'package:wayfern/ui/messages/widgets/messages_screen.dart';
import 'package:wayfern/ui/messages/widgets/thread_screen.dart';
import 'package:wayfern/ui/notifications/widgets/notifications_screen.dart';
import 'package:wayfern/ui/onboarding/widgets/onboarding_screen.dart';
import 'package:wayfern/ui/profile/widgets/profile_screen.dart';
import 'package:wayfern/ui/search/widgets/search_screen.dart';
import 'package:wayfern/ui/section/widgets/section_screen.dart';
import 'package:wayfern/ui/settings/widgets/settings_screen.dart';
import 'package:wayfern/ui/shell/widgets/shell_screen.dart';
import 'package:wayfern/ui/splash/widgets/splash_screen.dart';
import 'package:wayfern/ui/trips/widgets/trip_screen.dart';
import 'package:wayfern/ui/trips/widgets/trips_screen.dart';
import 'package:wayfern/ui/wishlist/widgets/wishlist_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect after sign in and sign out.
  final authChanges = ValueNotifier<int>(0);
  ref.listen(authRepositoryProvider, (_, _) => authChanges.value++);
  final router = _createRouter(ref, authChanges);
  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

GoRouter _createRouter(Ref ref, Listenable refresh) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      // The splash screen loads the app and then moves on by itself.
      if (location == Routes.splash) return null;
      final auth = ref.read(authRepositoryProvider);
      if (!auth.isReady) return Routes.splash;
      if (!ref.read(settingsRepositoryProvider).onboardingDone) {
        return location == Routes.onboarding ? null : Routes.onboarding;
      }
      if (!auth.isSignedIn) {
        return location == Routes.login ? null : Routes.login;
      }
      if (location == Routes.login || location == Routes.onboarding) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const AuthScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ShellScreen(shell: shell),
        branches: [
          _branch(Routes.home, const HomeScreen()),
          _branch(Routes.explore, const ExploreScreen()),
          _branch(Routes.map, const MapScreen()),
          _branch(Routes.bookings, const BookingsScreen()),
          _branch(Routes.profile, const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: Routes.searchPath,
        builder: (_, state) => SearchScreen(
          args: (
            query: state.uri.queryParameters['q'] ?? '',
            category: state.uri.queryParameters['category'] ?? allCategory,
          ),
        ),
      ),
      GoRoute(
        path: Routes.sectionPath,
        builder: (_, state) => SectionScreen(
          args: (
            section:
                DestinationSection.values
                    .asNameMap()[state.pathParameters['name']] ??
                DestinationSection.nearby,
            category: state.uri.queryParameters['category'] ?? allCategory,
          ),
        ),
      ),
      GoRoute(path: Routes.wishlist, builder: (_, _) => const WishlistScreen()),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.trips, builder: (_, _) => const TripsScreen()),
      GoRoute(
        path: Routes.community,
        builder: (_, _) => const CommunityScreen(),
      ),
      GoRoute(
        path: Routes.messages,
        builder: (_, _) => const MessagesScreen(),
        routes: [
          GoRoute(
            path: Routes.partnerPath,
            builder: (_, state) => ThreadScreen(
              partnerId: state.pathParameters['partnerId']!,
              partnerName: state.uri.queryParameters['name'] ?? 'Traveler',
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.tripPath,
        builder: (_, state) => TripScreen(tripId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.destinationPath,
        builder: (_, state) => _forDestination(
          state,
          (destination) => DetailsScreen(destination: destination),
        ),
        routes: [
          GoRoute(
            path: Routes.chatPath,
            builder: (_, state) => _forDestination(
              state,
              (destination) => ChatScreen(destination: destination),
            ),
          ),
          GoRoute(
            path: Routes.reviewsPath,
            builder: (_, state) => _forDestination(
              state,
              (destination) => ReviewsScreen(destination: destination),
            ),
          ),
        ],
      ),
    ],
  );
}

/// One bottom navigation tab.
StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );
}

/// Watches the destination, so its rating follows new reviews while the
/// screen is open.
Widget _forDestination(
  GoRouterState state,
  Widget Function(Destination destination) build,
) {
  return Consumer(
    builder: (context, ref, _) {
      final id = state.pathParameters['id']!;
      final destinations = ref.watch(destinationRepositoryProvider);
      final destination = destinations.findById(id);
      if (destination != null) return build(destination);
      // Not on the device yet: it is being fetched.
      if (destinations.isResolving(id)) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      return _notFound();
    },
  );
}

Widget _notFound() {
  return Scaffold(
    appBar: AppBar(),
    body: const EmptyState(
      icon: Icons.location_off_outlined,
      title: 'Destination not found',
      message: 'It may have been removed.',
    ),
  );
}
