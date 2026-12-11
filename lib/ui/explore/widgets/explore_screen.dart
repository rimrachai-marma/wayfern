import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/section_header.dart';
import 'package:wayfern/ui/explore/view_models/explore_viewmodel.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exploreViewModelProvider);
    final viewModel = ref.read(exploreViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Community',
            icon: const Icon(Icons.forum_outlined),
            onPressed: () => context.push(Routes.community),
          ),
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push(Routes.search()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const SectionHeader('Browse by country'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final country in state.countries)
                  ActionChip(
                    label: Text(country),
                    onPressed: () =>
                        context.push(Routes.search(query: country)),
                  ),
              ],
            ),
          ),
          const SectionHeader('Popular destinations'),
          CategoryChips(
            selected: state.category,
            onSelected: viewModel.selectCategory,
          ),
          const SizedBox(height: 16),
          for (final destination in state.popular)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: DestinationTile(destination),
            ),
        ],
      ),
    );
  }
}
