import 'package:flutter/foundation.dart';

/// Recently viewed destinations and recent search terms.
abstract class HistoryRepository extends ChangeNotifier {
  List<String> get recentlyViewedIds;
  List<String> get recentSearches;

  Future<void> addViewed(String id);

  Future<void> addSearch(String query);

  Future<void> clearSearches();
}
