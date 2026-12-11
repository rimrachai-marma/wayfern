import 'dart:async';

import 'package:wayfern/data/services/connectivity_service.dart';

/// A connection a test can switch off and on.
class FakeConnectivityService implements ConnectivityService {
  final _changes = StreamController<bool>.broadcast();

  void setOnline({required bool online}) => _changes.add(online);

  @override
  Stream<bool> watchOnline() => _changes.stream;
}
