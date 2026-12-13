import 'package:wayfern/domain/use_cases/destination_sections.dart';

/// Every path in the app.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const home = '/home';
  static const explore = '/explore';
  static const map = '/map';
  static const bookings = '/bookings';
  static const profile = '/profile';
  static const searchPath = '/search';
  static const wishlist = '/wishlist';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const trips = '/trips';
  static const community = '/community';
  static const messages = '/messages';
  static const partnerPath = ':partnerId';

  /// A private conversation. The name travels in the address so the screen can
  /// show it before any message exists.
  static String thread(String partnerId, String name) => Uri(
    path: '$messages/$partnerId',
    queryParameters: {'name': name},
  ).toString();
  static const tripPath = '/trips/:id';
  static const sectionPath = '/section/:name';
  static const destinationPath = '/destination/:id';
  static const chatPath = 'chat';
  static const reviewsPath = 'reviews';

  static String search({String? query, String? category}) => Uri(
    path: searchPath,
    queryParameters: {'q': ?query, 'category': ?category},
  ).toString();

  static String section(DestinationSection section, {String? category}) => Uri(
    path: '/section/${section.name}',
    queryParameters: category == null ? null : {'category': category},
  ).toString();

  static String trip(String id) => '$trips/$id';

  static String destination(String id) => '/destination/$id';

  static String chat(String id) => '${destination(id)}/$chatPath';

  static String reviews(String id) => '${destination(id)}/$reviewsPath';
}
