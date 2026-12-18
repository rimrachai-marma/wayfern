import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

/// Which section to show, and the category it opens with.
typedef SectionArgs = ({DestinationSection section, String category});

final sectionViewModelProvider = NotifierProvider.autoDispose
    .family<SectionViewModel, SectionState, SectionArgs>(SectionViewModel.new);

class SectionState {
  const SectionState({
    required this.category,
    required this.needsLocation,
    this.places = const [],
    this.hasMore = false,
    this.loading = false,
    this.loadingMore = false,
  });

  final String category;

  /// The section is measured from the user, and there is no location yet.
  final bool needsLocation;

  /// The places shown, a page at a time.
  final List<Destination> places;
  final bool hasMore;

  /// True while the first page of a category is on its way.
  final bool loading;

  /// True while the next page is on its way.
  final bool loadingMore;

  SectionState copyWith({
    String? category,
    bool? needsLocation,
    List<Destination>? places,
    bool? hasMore,
    bool? loading,
    bool? loadingMore,
  }) => SectionState(
    category: category ?? this.category,
    needsLocation: needsLocation ?? this.needsLocation,
    places: places ?? this.places,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The places of one home screen section, from the database a page at a time.
class SectionViewModel extends Notifier<SectionState> {
  SectionViewModel(this.args);

  final SectionArgs args;

  /// Goes up with every new load, so a slow answer to an old one is dropped.
  var _generation = 0;

  /// True when the places come from the copy on the device.
  var _offline = false;

  bool get _needsLocation =>
      args.section == DestinationSection.nearby &&
      ref.read(locationRepositoryProvider).location == null;

  @override
  SectionState build() {
    // A new location puts the places in a new order, from the first page.
    ref.listen(locationRepositoryProvider, (_, _) {
      state = state.copyWith(needsLocation: _needsLocation);
      unawaited(_load(state.category));
    });
    Future.microtask(() => _load(args.category));
    return SectionState(
      category: args.category,
      needsLocation: _needsLocation,
      loading: !_needsLocation,
    );
  }

  /// A new category starts again from the first page.
  void selectCategory(String category) {
    state = state.copyWith(category: category, loading: true);
    unawaited(_load(category));
  }

  Future<void> _load(String category) async {
    final generation = ++_generation;
    final page = await ref
        .read(destinationSearchRepositoryProvider)
        .section(
          args.section,
          category: category,
          from: ref.read(locationRepositoryProvider).location,
          viewed: ref.read(historyRepositoryProvider).viewed,
        );
    if (!ref.mounted || generation != _generation) return;
    _offline = page.offline;
    state = state.copyWith(
      places: page.results,
      hasMore: page.hasMore,
      loading: false,
      loadingMore: false,
    );
  }

  /// Adds the next page. Returns false when it could not be loaded.
  Future<bool> loadMore() async {
    if (!state.hasMore || state.loading || state.loadingMore) return true;
    final generation = _generation;
    state = state.copyWith(loadingMore: true);
    SearchPage? page;
    try {
      page = await ref
          .read(destinationSearchRepositoryProvider)
          .section(
            args.section,
            category: state.category,
            from: ref.read(locationRepositoryProvider).location,
            viewed: ref.read(historyRepositoryProvider).viewed,
            offset: state.places.length,
            offline: _offline,
          );
    } on Exception {
      // The button shows again, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    if (page == null) {
      state = state.copyWith(loadingMore: false);
      return false;
    }
    final shown = {for (final d in state.places) d.id};
    state = state.copyWith(
      places: [
        ...state.places,
        ...page.results.where((d) => !shown.contains(d.id)),
      ],
      hasMore: page.hasMore,
      loadingMore: false,
    );
    return true;
  }
}
