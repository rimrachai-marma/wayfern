import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// What a tapped notification asks the app to open.
sealed class PushTap {
  const PushTap();
}

/// Open the private conversation with this person.
class OpenThread extends PushTap {
  const OpenThread({required this.partnerId, required this.partnerName});

  final String partnerId;
  final String partnerName;
}

/// Open the community feed, where the new comment is.
class OpenCommunity extends PushTap {
  const OpenCommunity();
}

/// Open the notifications list, where the new offer is.
class OpenNotifications extends PushTap {
  const OpenNotifications();
}

/// Talks to Firebase Cloud Messaging, which delivers notifications to phones.
///
/// Uses `getToken`, which this Firebase version marks deprecated in favour of
/// a new `register()` API. The classic token is what Firebase's server API
/// documents for its `token` field, so it is kept on purpose.
///
/// Every answer is "nothing" instead of an error when alerts are not set up,
/// so the rest of the app never has to check. They only work on Android, with
/// the four FIREBASE_ values added to supabase.env.json (see
/// docs/push-notifications.md).
class PushService {
  const PushService();

  /// Firebase's address for this app. These four values are not secrets: they
  /// are only used to say which project to talk to.
  static const _options = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
  );

  bool get isAvailable =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      _options.apiKey.isNotEmpty &&
      _options.appId.isNotEmpty &&
      _options.messagingSenderId.isNotEmpty &&
      _options.projectId.isNotEmpty;

  /// The one start-up in progress or finished. Several parts of the app ask
  /// for Firebase at once after login, and starting it twice at the same time
  /// can fail, so they all wait for this same start.
  static Future<bool>? _starting;

  /// Starts Firebase. True when it is ready to use.
  Future<bool> initialize() {
    if (!isAvailable) return Future.value(false);
    return _starting ??= _start();
  }

  Future<bool> _start() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: _options);
      }
      return true;
    } on Object catch (error) {
      debugPrint('Could not start Firebase: $error');
      _starting = null; // let a later call try again
      return false;
    }
  }

  /// Asks permission to show notifications, then returns this phone's address.
  /// Null if alerts are unavailable or the user said no.
  Future<String?> requestToken() async {
    if (!await initialize()) return null;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }
      // ignore: deprecated_member_use
      return await messaging.getToken();
    } on Object catch (error) {
      debugPrint('Could not get a push token: $error');
      return null;
    }
  }

  /// This phone's address, without asking for permission.
  Future<String?> currentToken() async {
    if (Firebase.apps.isEmpty) return null;
    try {
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } on Object catch (_) {
      return null;
    }
  }

  /// Firebase sometimes gives the phone a new address.
  Stream<String> get tokenRefreshes => Firebase.apps.isEmpty
      ? const Stream.empty()
      // ignore: deprecated_member_use
      : FirebaseMessaging.instance.onTokenRefresh;

  /// Notifications tapped while the app was open in the background.
  Stream<PushTap> get taps => Firebase.apps.isEmpty
      ? const Stream.empty()
      : FirebaseMessaging.onMessageOpenedApp
            .map(_tapOf)
            .where((tap) => tap != null)
            .cast<PushTap>();

  /// The notification that was tapped to start the app, if any.
  Future<PushTap?> launchTap() async {
    if (Firebase.apps.isEmpty) return null;
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _tapOf(message);
  }

  PushTap? _tapOf(RemoteMessage message) => tapFromData(message.data);

  /// Works out what a notification's hidden data asks for. Null when it asks
  /// for nothing the app knows.
  @visibleForTesting
  static PushTap? tapFromData(Map<String, dynamic> data) {
    if (data['type'] == 'comment') return const OpenCommunity();
    if (data['type'] == 'offer') return const OpenNotifications();
    final id = data['partner_id'];
    if (id is! String) return null;
    final name = data['partner_name'];
    return OpenThread(
      partnerId: id,
      partnerName: name is String ? name : 'Traveler',
    );
  }
}
