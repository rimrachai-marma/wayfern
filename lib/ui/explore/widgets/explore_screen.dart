import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/load_more_footer.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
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
          // One row that scrolls sideways, so more countries never push the
          // rest of the screen down.
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: state.countries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _CountryCard(
                state.countries[index],
                onTap: () => context.push(
                  Routes.search(query: state.countries[index].name),
                ),
              ),
            ),
          ),
          const SectionHeader('Popular destinations'),
          CategoryChips(
            selected: state.category,
            onSelected: viewModel.selectCategory,
          ),
          const SizedBox(height: 16),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          for (final destination in state.popular)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: DestinationTile(destination),
            ),
          if (state.hasMore && !state.loading)
            LoadMoreFooter(
              loading: state.loadingMore,
              onLoadMore: viewModel.loadMore,
            ),
        ],
      ),
    );
  }
}

/// A country as a photo card: the name and number of places sit on the photo.
class _CountryCard extends StatelessWidget {
  const _CountryCard(this.country, {required this.onTap});

  final CountryInfo country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final places = country.places == 1 ? '1 place' : '${country.places} places';
    return Semantics(
      button: true,
      label: '${country.name}, $places',
      child: Material(
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 104,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Photo(country.imageUrl),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xCC000000)],
                      stops: [0.35, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        country.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        places,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
