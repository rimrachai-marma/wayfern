import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/settings/settings_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/auth/view_models/auth_viewmodel.dart';
import 'package:wayfern/ui/auth/widgets/auth_screen.dart';
import 'package:wayfern/ui/booking/view_models/booking_viewmodel.dart';
import 'package:wayfern/ui/booking/widgets/booking_screen.dart';
import 'package:wayfern/ui/bookings/view_models/bookings_viewmodel.dart';
import 'package:wayfern/ui/bookings/widgets/bookings_screen.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/details/view_models/details_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/details_screen.dart';
import 'package:wayfern/ui/explore/view_models/explore_viewmodel.dart';
import 'package:wayfern/ui/explore/widgets/explore_screen.dart';
import 'package:wayfern/ui/home/view_models/home_viewmodel.dart';
import 'package:wayfern/ui/home/widgets/home_screen.dart';
import 'package:wayfern/ui/map/view_models/map_viewmodel.dart';
import 'package:wayfern/ui/map/widgets/map_screen.dart';
import 'package:wayfern/ui/notifications/view_models/notifications_viewmodel.dart';
import 'package:wayfern/ui/notifications/widgets/notifications_screen.dart';
import 'package:wayfern/ui/onboarding/view_models/onboarding_viewmodel.dart';
import 'package:wayfern/ui/onboarding/widgets/onboarding_screen.dart';
import 'package:wayfern/ui/profile/view_models/profile_viewmodel.dart';
import 'package:wayfern/ui/profile/widgets/profile_screen.dart';
import 'package:wayfern/ui/search/view_models/search_viewmodel.dart';
import 'package:wayfern/ui/search/widgets/search_screen.dart';
import 'package:wayfern/ui/section/view_models/section_viewmodel.dart';
import 'package:wayfern/ui/section/widgets/section_screen.dart';
import 'package:wayfern/ui/shell/widgets/shell_screen.dart';
import 'package:wayfern/ui/splash/view_models/splash_viewmodel.dart';
import 'package:wayfern/ui/splash/widgets/splash_screen.dart';
import 'package:wayfern/ui/wishlist/view_models/wishlist_viewmodel.dart';
import 'package:wayfern/ui/wishlist/widgets/wishlist_screen.dart';

GoRouter createRouter({
  required AuthRepository authRepository,
  required SettingsRepository settingsRepository,
}) {
  return GoRouter(
    initialLocation: Routes.splash,
    // Re-run the redirect after sign in and sign out.
    refreshListenable: authRepository,
    redirect: (context, state) {
      final location = state.matchedLocation;
      // The splash screen loads the app and then moves on by itself.
      if (location == Routes.splash) return null;
      if (!authRepository.isReady) return Routes.splash;
      if (!settingsRepository.onboardingDone) {
        return location == Routes.onboarding ? null : Routes.onboarding;
      }
      if (!authRepository.isSignedIn) {
        return location == Routes.login ? null : Routes.login;
      }
      if (location == Routes.login || location == Routes.onboarding) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) => _screen(
          (c) => SplashViewModel(
            authRepository: c.read(),
            destinationRepository: c.read(),
          ),
          (viewModel) => SplashScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => _screen(
          (c) => OnboardingViewModel(settingsRepository: c.read()),
          (viewModel) => OnboardingScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.login,
        builder: (_, _) => _screen(
          (c) => AuthViewModel(authRepository: c.read()),
          (viewModel) => AuthScreen(viewModel: viewModel),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ShellScreen(shell: shell),
        branches: [
          _branch(
            Routes.home,
            (c) => HomeViewModel(
              authRepository: c.read(),
              destinationRepository: c.read(),
              historyRepository: c.read(),
              locationRepository: c.read(),
            ),
            (viewModel) => HomeScreen(viewModel: viewModel),
          ),
          _branch(
            Routes.explore,
            (c) => ExploreViewModel(destinationRepository: c.read()),
            (viewModel) => ExploreScreen(viewModel: viewModel),
          ),
          _branch(
            Routes.map,
            (c) => MapViewModel(destinationRepository: c.read()),
            (viewModel) => MapScreen(viewModel: viewModel),
          ),
          _branch(
            Routes.bookings,
            (c) => BookingsViewModel(
              bookingRepository: c.read(),
              destinationRepository: c.read(),
            ),
            (viewModel) => BookingsScreen(viewModel: viewModel),
          ),
          _branch(
            Routes.profile,
            (c) => ProfileViewModel(
              authRepository: c.read(),
              favoriteRepository: c.read(),
            ),
            (viewModel) => ProfileScreen(viewModel: viewModel),
          ),
        ],
      ),
      GoRoute(
        path: Routes.searchPath,
        builder: (_, state) => _screen(
          (c) => SearchViewModel(
            destinationRepository: c.read(),
            historyRepository: c.read(),
            initialQuery: state.uri.queryParameters['q'] ?? '',
            initialCategory:
                state.uri.queryParameters['category'] ?? allCategory,
          ),
          (viewModel) => SearchScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.sectionPath,
        builder: (_, state) => _screen(
          (c) => SectionViewModel(
            section:
                DestinationSection.values
                    .asNameMap()[state.pathParameters['name']] ??
                DestinationSection.nearby,
            destinationRepository: c.read(),
            locationRepository: c.read(),
            initialCategory:
                state.uri.queryParameters['category'] ?? allCategory,
          ),
          (viewModel) => SectionScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.wishlist,
        builder: (_, _) => _screen(
          (c) => WishlistViewModel(
            favoriteRepository: c.read(),
            destinationRepository: c.read(),
          ),
          (viewModel) => WishlistScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => _screen(
          (c) => NotificationsViewModel(notificationRepository: c.read()),
          (viewModel) => NotificationsScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.destinationPath,
        builder: (context, state) => _forDestination(
          context,
          state,
          (destination) => _screen(
            (c) => DetailsViewModel(
              destination: destination,
              destinationRepository: c.read(),
              historyRepository: c.read(),
            ),
            (viewModel) => DetailsScreen(viewModel: viewModel),
          ),
        ),
        routes: [
          GoRoute(
            path: Routes.bookingPath,
            builder: (context, state) => _forDestination(
              context,
              state,
              (destination) => _screen(
                (c) => BookingViewModel(
                  destination: destination,
                  bookingRepository: c.read(),
                ),
                (viewModel) => BookingScreen(viewModel: viewModel),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Creates a view model for a screen and disposes it with the screen.
Widget _screen<T extends ChangeNotifier>(
  T Function(BuildContext context) create,
  Widget Function(T viewModel) build,
) {
  return ChangeNotifierProvider<T>(
    create: create,
    child: Builder(builder: (context) => build(context.read<T>())),
  );
}

/// One bottom navigation tab.
StatefulShellBranch _branch<T extends ChangeNotifier>(
  String path,
  T Function(BuildContext context) create,
  Widget Function(T viewModel) build,
) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => _screen(create, build))],
  );
}

Widget _forDestination(
  BuildContext context,
  GoRouterState state,
  Widget Function(Destination destination) build,
) {
  final destination = context.read<DestinationRepository>().findById(
    state.pathParameters['id']!,
  );
  if (destination != null) return build(destination);
  return Scaffold(
    appBar: AppBar(),
    body: const EmptyState(
      icon: Icons.location_off_outlined,
      title: 'Destination not found',
      message: 'It may have been removed.',
    ),
  );
}
