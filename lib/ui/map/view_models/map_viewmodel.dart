import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';

final mapViewModelProvider =
    NotifierProvider.autoDispose<MapViewModel, MapViewState>(MapViewModel.new);

class MapViewState {
  const MapViewState({
    required this.query,
    required this.category,
    required this.selectedId,
    required this.visible,
    this.loading = false,
  });

  final String query;
  final String category;
  final String selectedId;
  final List<Destination> visible;

  /// True while the places for the filters above are on their way.
  final bool loading;

  /// The highlighted destination, or null when nothing matches the filters.
  Destination? get selected =>
      visible.where((d) => d.id == selectedId).firstOrNull ??
      visible.firstOrNull;

  MapViewState copyWith({
    String? query,
    String? category,
    String? selectedId,
    List<Destination>? visible,
    bool? loading,
  }) => MapViewState(
    query: query ?? this.query,
    category: category ?? this.category,
    selectedId: selectedId ?? this.selectedId,
    visible: visible ?? this.visible,
    loading: loading ?? this.loading,
  );
}

/// The pins come from the database for the filters chosen, not from a list of
/// every place on the device.
class MapViewModel extends Notifier<MapViewState> {
  /// Goes up with every new filter, so a slow answer to an old one is dropped.
  var _generation = 0;

  @override
  MapViewState build() {
    scheduleMicrotask(() => unawaited(_load()));
    return const MapViewState(
      query: '',
      category: allCategory,
      selectedId: 'eiffel',
      visible: [],
      loading: true,
    );
  }

  void select(String id) => state = state.copyWith(selectedId: id);

  /// Applies new filters and highlights the first match. Completes when the
  /// places are in.
  Future<void> filter({String? query, String? category}) {
    state = state.copyWith(
      query: query ?? state.query,
      category: category ?? state.category,
      loading: true,
    );
    return _load(highlightFirst: true);
  }

  Future<void> _load({bool highlightFirst = false}) async {
    final generation = ++_generation;
    final places = await ref
        .read(destinationSearchRepositoryProvider)
        .mapPlaces(text: state.query, category: state.category);
    if (!ref.mounted || generation != _generation) return;
    state = state.copyWith(
      visible: places,
      loading: false,
      selectedId: highlightFirst
          ? places.firstOrNull?.id ?? state.selectedId
          : state.selectedId,
    );
  }
}

/// Where the user is, to mark on the map. Null if not known.
final mapUserLocationProvider = Provider<UserLocation?>(
  (ref) => ref.watch(locationRepositoryProvider.select((s) => s.location)),
);
