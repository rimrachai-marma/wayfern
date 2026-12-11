import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/section/view_models/section_viewmodel.dart';

/// Every destination in one home screen section.
class SectionScreen extends StatelessWidget {
  const SectionScreen({required this.viewModel, super.key});

  final SectionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(viewModel.section.title)),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final places = viewModel.places;
          return Column(
            children: [
              const SizedBox(height: 8),
              CategoryChips(
                selected: viewModel.category,
                onSelected: viewModel.selectCategory,
              ),
              Expanded(
                child: places.isEmpty
                    ? const EmptyState(
                        icon: Icons.travel_explore,
                        title: 'Nothing here yet',
                        message: 'Try another category.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: places.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => DestinationTile(places[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
