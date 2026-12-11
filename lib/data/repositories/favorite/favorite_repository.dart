import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ids of the saved destinations.
abstract class FavoriteRepository extends Notifier<Set<String>> {
  Future<void> toggle(String id);
}
