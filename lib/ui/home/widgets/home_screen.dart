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

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.viewModel, super.key});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final recent = viewModel.recentlyViewed;
          return ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              HomeHeader(
                userName: viewModel.userName,
                locationLabel: viewModel.locationLabel,
                isLocating: viewModel.isLocating,
              ),
              SectionHeader(
                DestinationSection.nearby.title,
                onSeeAll: () => context.push(
                  Routes.section(
                    DestinationSection.nearby,
                    category: viewModel.category,
                  ),
                ),
              ),
              CategoryChips(
                selected: viewModel.category,
                onSelected: viewModel.selectCategory,
              ),
              const SizedBox(height: 16),
              _Carousel(viewModel.nearby),
              SectionHeader(
                DestinationSection.recommended.title,
                onSeeAll: () => context.push(
                  Routes.section(DestinationSection.recommended),
                ),
              ),
              _Carousel(viewModel.recommended),
              SectionHeader(
                DestinationSection.favorites.title,
                onSeeAll: () =>
                    context.push(Routes.section(DestinationSection.favorites)),
              ),
              _Carousel(viewModel.favorites),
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
