import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the device has a network connection.
class ConnectivityService {
  const ConnectivityService();

  /// Sends the current answer, then a new one whenever it changes.
  Stream<bool> watchOnline() async* {
    final connectivity = Connectivity();
    yield _isOnline(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(_isOnline);
  }

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
