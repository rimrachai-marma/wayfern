import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

/// Which section to show, and the category it opens with.
typedef SectionArgs = ({DestinationSection section, String category});

final sectionViewModelProvider = NotifierProvider.autoDispose
    .family<SectionViewModel, SectionState, SectionArgs>(SectionViewModel.new);

typedef SectionState = ({
  String category,
  List<Destination> places,
  bool hasMore,

  /// The section is measured from the user, and there is no location yet.
  bool needsLocation,
});

class SectionViewModel extends Notifier<SectionState> {
  SectionViewModel(this.args);

  static const pageSize = 20;

  final SectionArgs args;

  @override
  SectionState build() {
    // A new location reorders the places but keeps as many of them open.
    ref.listen(
      locationRepositoryProvider,
      (_, _) => state = _stateFor(state.category, _shown),
    );
    _shown = pageSize;
    return _stateFor(args.category, _shown);
  }

  /// How many places the list is open to.
  var _shown = pageSize;

  /// A new category starts again from the first page.
  void selectCategory(String category) =>
      state = _stateFor(category, _shown = pageSize);

  /// The destinations are already on the device, so this only shows more.
  void loadMore() => state = _stateFor(state.category, _shown += pageSize);

  SectionState _stateFor(String category, int count) {
    final from = ref.read(locationRepositoryProvider).location;
    final places = destinationsIn(
      args.section,
      ref.read(destinationRepositoryProvider).destinations,
      category: category,
      from: from,
      viewed: ref.read(historyRepositoryProvider).viewed,
    );
    return (
      category: category,
      places: places.take(count).toList(),
      hasMore: places.length > count,
      needsLocation: args.section == DestinationSection.nearby && from == null,
    );
  }
}
