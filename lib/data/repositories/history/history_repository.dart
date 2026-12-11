import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Recently viewed destination ids and recent search terms.
typedef History = ({List<String> viewed, List<String> searches});

abstract class HistoryRepository extends Notifier<History> {
  Future<void> addViewed(String id);

  Future<void> addSearch(String query);

  Future<void> clearSearches();
}
