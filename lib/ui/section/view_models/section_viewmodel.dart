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

  /// The section is measured from the user, and there is no location yet.
  bool needsLocation,
});

class SectionViewModel extends Notifier<SectionState> {
  SectionViewModel(this.args);

  final SectionArgs args;

  @override
  SectionState build() {
    ref.listen(
      locationRepositoryProvider,
      (_, _) => selectCategory(state.category),
    );
    return _stateFor(args.category);
  }

  void selectCategory(String category) => state = _stateFor(category);

  SectionState _stateFor(String category) {
    final from = ref.read(locationRepositoryProvider).location;
    return (
      category: category,
      places: destinationsIn(
        args.section,
        ref.read(destinationRepositoryProvider).destinations,
        category: category,
        from: from,
        viewed: ref.read(historyRepositoryProvider).viewed,
      ),
      needsLocation: args.section == DestinationSection.nearby && from == null,
    );
  }
}
