import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/load_more_footer.dart';
import 'package:wayfern/ui/location/widgets/location_sheet.dart';
import 'package:wayfern/ui/location/widgets/set_location_prompt.dart';
import 'package:wayfern/ui/section/view_models/section_viewmodel.dart';

/// Every destination in one home screen section.
class SectionScreen extends ConsumerWidget {
  const SectionScreen({required this.args, super.key});

  final SectionArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(args.section.title)),
      body: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(sectionViewModelProvider(args));
          final viewModel = ref.read(sectionViewModelProvider(args).notifier);
          final places = state.places;
          return Column(
            children: [
              const SizedBox(height: 8),
              CategoryChips(
                selected: state.category,
                onSelected: viewModel.selectCategory,
              ),
              // Outside the list, so the gap stays while it scrolls. A thin bar
              // shows while a category is on its way from the database.
              SizedBox(
                height: 12,
                child: state.loading && !state.needsLocation
                    ? const Align(child: LinearProgressIndicator(minHeight: 2))
                    : null,
              ),
              Expanded(
                child: state.needsLocation
                    ? Center(
                        child: SetLocationPrompt(
                          onPressed: () =>
                              unawaited(showLocationPicker(context)),
                        ),
                      )
                    : state.loading && places.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : places.isEmpty
                    ? const EmptyState(
                        icon: Icons.travel_explore,
                        title: 'Nothing here yet',
                        message: 'Try another category.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: places.length + (state.hasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => i < places.length
                            ? DestinationTile(places[i])
                            : LoadMoreFooter(
                                loading: state.loadingMore,
                                onLoadMore: viewModel.loadMore,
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
