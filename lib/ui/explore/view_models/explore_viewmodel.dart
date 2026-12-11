import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

final exploreViewModelProvider =
    NotifierProvider.autoDispose<ExploreViewModel, ExploreState>(
      ExploreViewModel.new,
    );

typedef ExploreState = ({
  String category,
  List<String> countries,
  List<Destination> popular,
});

class ExploreViewModel extends Notifier<ExploreState> {
  @override
  ExploreState build() => _stateFor(allCategory);

  void selectCategory(String category) => state = _stateFor(category);

  ExploreState _stateFor(String category) {
    final all = ref.read(destinationRepositoryProvider).destinations;
    return (
      category: category,
      countries: all.map((d) => d.country).toSet().toList()..sort(),
      popular: searchDestinations(all, category: category),
    );
  }
}
