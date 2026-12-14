import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/search/view_models/search_viewmodel.dart';
import 'package:wayfern/ui/search/widgets/search_filters.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({required this.args, super.key});

  final SearchArgs args;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _text = TextEditingController(text: widget.args.query);

  SearchViewModel get _viewModel =>
      ref.read(searchViewModelProvider(widget.args).notifier);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _useRecent(String query) {
    _text.text = query;
    _viewModel.setQuery(query);
  }

  Future<void> _loadMore() async {
    final loaded = await _viewModel.loadMore();
    if (!loaded && mounted) {
      showMessage(context, 'Could not load more places.');
    }
  }

  void _showFilters() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => SearchFilters(args: widget.args),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(searchViewModelProvider(widget.args));
          final results = state.results;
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
                selected: state.category,
                onSelected: _viewModel.selectCategory,
              ),
              if (state.query.isEmpty && state.recentSearches.isNotEmpty)
                _RecentSearches(
                  searches: state.recentSearches,
                  onSelected: _useRecent,
                  onClear: _viewModel.clearHistory,
                ),
              if (state.offline)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    'No connection. Searching the copy saved on this device.',
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                ),
              // Outside the list, so the gap stays while it scrolls.
              SizedBox(
                height: 12,
                child: state.loading
                    ? const Align(child: LinearProgressIndicator(minHeight: 2))
                    : null,
              ),
              Expanded(
                child: results.isEmpty && !state.hasMore
                    ? state.loading
                          ? const SizedBox()
                          : const EmptyState(
                              icon: Icons.search_off,
                              title: 'No results',
                              message: 'Try another word, category or budget.',
                            )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: results.length + (state.hasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => i < results.length
                            ? DestinationTile(
                                results[i],
                                onOpen: _viewModel.saveSearch,
                              )
                            : Center(
                                child: state.loadingMore
                                    ? const CircularProgressIndicator()
                                    : OutlinedButton(
                                        onPressed: () => unawaited(_loadMore()),
                                        child: const Text('Load more'),
                                      ),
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
                    avatar: Icon(
                      Icons.history,
                      size: 16,
                      color: context.colors.onSurfaceVariant,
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
