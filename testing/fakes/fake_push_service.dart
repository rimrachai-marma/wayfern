import 'dart:async';

import 'package:wayfern/data/services/push_service.dart';

/// A pretend Firebase: hands out a phone address, and can fake a refresh.
class FakePushService implements PushService {
  FakePushService({this.deviceToken = 'token-1'});

  /// Null means alerts are unavailable, or the user refused permission.
  String? deviceToken;
  final _refreshes = StreamController<String>.broadcast();

  void refreshTo(String token) {
    deviceToken = token;
    _refreshes.add(token);
  }

  @override
  bool get isAvailable => deviceToken != null;

  @override
  Future<bool> initialize() async => deviceToken != null;

  @override
  Future<String?> requestToken() async => deviceToken;

  @override
  Future<String?> currentToken() async => deviceToken;

  @override
  Stream<String> get tokenRefreshes => _refreshes.stream;

  @override
  Stream<PushTap> get taps => const Stream.empty();

  @override
  Future<PushTap?> launchTap() async => null;
}
