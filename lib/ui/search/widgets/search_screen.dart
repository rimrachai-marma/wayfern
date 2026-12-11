import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/search/view_models/search_viewmodel.dart';
import 'package:wayfern/ui/search/widgets/search_filters.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.viewModel, super.key});

  final SearchViewModel viewModel;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _text = TextEditingController(text: widget.viewModel.query);

  SearchViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _useRecent(String query) {
    _text.text = query;
    _viewModel.setQuery(query);
  }

  void _showFilters() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => SearchFilters(viewModel: _viewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final results = _viewModel.results;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: TextField(
                  controller: _text,
                  textInputAction: TextInputAction.search,
                  onChanged: _viewModel.setQuery,
                  onSubmitted: (_) => _viewModel.saveSearch(),
                  decoration: InputDecoration(
                    hintText: 'Where do you want to go?',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Filters',
                      icon: const Icon(Icons.tune),
                      onPressed: _showFilters,
                    ),
                  ),
                ),
              ),
              CategoryChips(
                selected: _viewModel.category,
                onSelected: _viewModel.selectCategory,
              ),
              if (_viewModel.query.isEmpty &&
                  _viewModel.recentSearches.isNotEmpty)
                _RecentSearches(
                  searches: _viewModel.recentSearches,
                  onSelected: _useRecent,
                  onClear: _viewModel.clearHistory,
                ),
              Expanded(
                child: results.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'No results',
                        message: 'Try another word, category or budget.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => DestinationTile(
                          results[i],
                          onOpen: _viewModel.saveSearch,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({
    required this.searches,
    required this.onSelected,
    required this.onClear,
  });

  final List<String> searches;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final query in searches)
                  ActionChip(
                    avatar: const Icon(
                      Icons.history,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    label: Text(query),
                    onPressed: () => onSelected(query),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onClear, child: const Text('Clear')),
        ],
      ),
    );
  }
}
