import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/trips/view_models/trips_viewmodel.dart';
import 'package:wayfern/ui/trips/widgets/trip_sheet.dart';
import 'package:wayfern/utils/formatters.dart';

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final details = await showTripSheet(context);
    if (details == null || !context.mounted) return;
    final id = ref
        .read(tripsViewModelProvider.notifier)
        .create(name: details.name, start: details.start, end: details.end);
    await context.push(Routes.trip(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsViewModelProvider);
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
      body: trips.isEmpty
          ? const EmptyState(
              icon: Icons.luggage_outlined,
              title: 'No trips yet',
              message: 'Create a trip and plan it day by day.',
            )
          : ListView.separated(
              // The bottom space keeps the last trip clear of the button.
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              itemCount: trips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final trip = trips[i];
                return ListTile(
                  tileColor: context.colors.surfaceContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: Icon(
                    Icons.luggage_outlined,
                    color: context.colors.primary,
                  ),
                  title: Text(trip.name),
                  subtitle: Text(
                    '${dates.formatShortDate(trip.start)} – '
                    '${dates.formatShortDate(trip.end)}\n'
                    '${pluralize(trip.days.length, 'day')} · '
                    '${pluralize(trip.stopCount, 'place')}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.trip(trip.id)),
                );
              },
            ),
    );
  }
}
