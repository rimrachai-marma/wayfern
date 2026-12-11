import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_card.dart';
import 'package:wayfern/ui/core/ui/section_header.dart';
import 'package:wayfern/ui/home/view_models/home_viewmodel.dart';
import 'package:wayfern/ui/home/widgets/home_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(homeViewModelProvider);
          final viewModel = ref.read(homeViewModelProvider.notifier);
          final recent = state.recentlyViewed;
          return ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              HomeHeader(
                userName: state.userName,
                locationLabel: state.locationLabel,
                isLocating: state.isLocating,
              ),
              SectionHeader(
                DestinationSection.nearby.title,
                onSeeAll: () => context.push(
                  Routes.section(
                    DestinationSection.nearby,
                    category: state.category,
                  ),
                ),
              ),
              CategoryChips(
                selected: state.category,
                onSelected: viewModel.selectCategory,
              ),
              const SizedBox(height: 16),
              _Carousel(state.nearby),
              SectionHeader(
                DestinationSection.recommended.title,
                onSeeAll: () => context.push(
                  Routes.section(DestinationSection.recommended),
                ),
              ),
              _Carousel(state.recommended),
              SectionHeader(
                DestinationSection.favorites.title,
                onSeeAll: () =>
                    context.push(Routes.section(DestinationSection.favorites)),
              ),
              _Carousel(state.favorites),
              if (recent.isNotEmpty) ...[
                const SectionHeader('Recently Viewed'),
                _Carousel(recent),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Carousel extends StatelessWidget {
  const _Carousel(this.items);

  final List<Destination> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Nothing in this category yet')),
      );
    }
    return SizedBox(
      height: 290,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (_, i) => DestinationCard(items[i]),
      ),
    );
  }
}
