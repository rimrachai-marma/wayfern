import 'package:flutter/foundation.dart';

abstract class FavoriteRepository extends ChangeNotifier {
  /// Ids of the saved destinations.
  Set<String> get ids;

  Future<void> toggle(String id);
}
