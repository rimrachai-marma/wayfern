import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/trip.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
import 'package:wayfern/ui/trips/view_models/trip_viewmodel.dart';
import 'package:wayfern/ui/trips/widgets/place_picker_sheet.dart';
import 'package:wayfern/ui/trips/widgets/trip_sheet.dart';

class TripScreen extends ConsumerWidget {
  const TripScreen({required this.tripId, super.key});

  final String tripId;

  Future<void> _delete(BuildContext context, TripViewModel viewModel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    unawaited(viewModel.delete());
    context.pop();
  }

  Future<void> _edit(
    BuildContext context,
    TripViewModel viewModel,
    Trip trip,
  ) async {
    final details = await showTripSheet(context, trip: trip);
    if (details == null) return;
    await viewModel.edit(
      name: details.name,
      start: details.start,
      end: details.end,
    );
  }

  Future<void> _addPlace(
    BuildContext context,
    TripViewModel viewModel,
    int day,
  ) async {
    final id = await showPlacePicker(context, viewModel.choicesFor(day));
    if (id != null) await viewModel.addStop(day, id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tripViewModelProvider(tripId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    if (state == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.luggage_outlined,
          title: 'Trip not found',
          message: 'It may have been deleted.',
        ),
      );
    }
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.trip.name),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context, viewModel, state.trip),
          ),
          IconButton(
            tooltip: 'Delete trip',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, viewModel),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          for (final (day, stops) in state.days.indexed) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 10),
              child: Text(
                'Day ${day + 1} · '
                '${dates.formatMediumDate(state.trip.dateOfDay(day))}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final (i, place) in stops.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Stop(
                  place,
                  onMoveUp: i == 0
                      ? null
                      : () => viewModel.moveStop(day, i, -1),
                  onMoveDown: i == stops.length - 1
                      ? null
                      : () => viewModel.moveStop(day, i, 1),
                  onRemove: () => viewModel.removeStop(day, i),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _addPlace(context, viewModel, day),
                icon: const Icon(Icons.add),
                label: const Text('Add a place'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop(
    this.place, {
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final Destination? place;

  /// Null when the stop is already first.
  final VoidCallback? onMoveUp;

  /// Null when the stop is already last.
  final VoidCallback? onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final place = this.place;
    return ListTile(
      tileColor: context.colors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: place == null
          ? const Icon(Icons.location_off_outlined)
          : ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Photo(place.imageUrl, width: 52, height: 52),
            ),
      title: Text(place?.name ?? 'No longer available'),
      subtitle: place == null ? null : Text(place.location),
      onTap: place == null
          ? null
          : () => context.push(Routes.destination(place.id)),
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: 'Edit stop',
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          if (onMoveUp case final up?)
            PopupMenuItem(value: up, child: const Text('Move up')),
          if (onMoveDown case final down?)
            PopupMenuItem(value: down, child: const Text('Move down')),
          PopupMenuItem(value: onRemove, child: const Text('Remove')),
        ],
      ),
    );
  }
}
