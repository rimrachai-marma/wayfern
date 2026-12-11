import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';
import 'package:wayfern/ui/search/view_models/search_viewmodel.dart';

/// Bottom sheet with sort order and budget.
class SearchFilters extends StatelessWidget {
  const SearchFilters({required this.viewModel, super.key});

  final SearchViewModel viewModel;

  static const _sortLabels = {
    SortBy.popularity: 'Popularity',
    SortBy.rating: 'Rating',
    SortBy.price: 'Lowest price',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort by',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final MapEntry(:key, :value) in _sortLabels.entries)
                    ChoiceChip(
                      label: Text(value),
                      selected: viewModel.sort == key,
                      onSelected: (_) => viewModel.setSort(key),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Budget: up to \$${viewModel.maxPrice.round()} a night',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                value: viewModel.maxPrice,
                min: SearchViewModel.minPrice,
                max: SearchViewModel.priceCeiling,
                divisions: 30,
                onChanged: viewModel.setMaxPrice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
