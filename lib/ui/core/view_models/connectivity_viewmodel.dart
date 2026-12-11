import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/services/service_providers.dart';

/// False while the device has no network.
final isOnlineProvider = StreamProvider<bool>(
  (ref) =>
      ref.watch(connectivityServiceProvider)?.watchOnline() ??
      Stream.value(true),
);
