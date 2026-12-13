import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

final mapViewModelProvider =
    NotifierProvider.autoDispose<MapViewModel, MapViewState>(MapViewModel.new);

class MapViewState {
  const MapViewState({
    required this.query,
    required this.category,
    required this.selectedId,
    required this.visible,
  });

  final String query;
  final String category;
  final String selectedId;
  final List<Destination> visible;

  /// The highlighted destination, or null when nothing matches the filters.
  Destination? get selected =>
      visible.where((d) => d.id == selectedId).firstOrNull ??
      visible.firstOrNull;
}

class MapViewModel extends Notifier<MapViewState> {
  @override
  MapViewState build() => MapViewState(
    query: '',
    category: allCategory,
    selectedId: 'eiffel',
    visible: _search('', allCategory),
  );

  void select(String id) {
    state = MapViewState(
      query: state.query,
      category: state.category,
      selectedId: id,
      visible: state.visible,
    );
  }

  /// Applies new filters and highlights the first match.
  void filter({String? query, String? category}) {
    final newQuery = query ?? state.query;
    final newCategory = category ?? state.category;
    final visible = _search(newQuery, newCategory);
    state = MapViewState(
      query: newQuery,
      category: newCategory,
      selectedId: visible.firstOrNull?.id ?? state.selectedId,
      visible: visible,
    );
  }

  List<Destination> _search(String query, String category) =>
      searchDestinations(
        ref.read(destinationRepositoryProvider).destinations,
        query: query,
        category: category,
      );
}

/// Where the user is, to mark on the map. Null if not known.
final mapUserLocationProvider = Provider<UserLocation?>(
  (ref) => ref.watch(locationRepositoryProvider.select((s) => s.location)),
);
