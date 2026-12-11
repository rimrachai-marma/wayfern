import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/section_header.dart';
import 'package:wayfern/ui/explore/view_models/explore_viewmodel.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({required this.viewModel, super.key});

  final ExploreViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push(Routes.search()),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            const SectionHeader('Browse by country'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final country in viewModel.countries)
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
              selected: viewModel.category,
              onSelected: viewModel.selectCategory,
            ),
            const SizedBox(height: 16),
            for (final destination in viewModel.popular)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: DestinationTile(destination),
              ),
          ],
        ),
      ),
    );
  }
}
