import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/trip.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/trips/view_models/trips_viewmodel.dart';

typedef TripDetails = ({String name, DateTime start, DateTime end});

/// Asks for a name and dates, filled in from [trip] when editing one. Returns
/// null if closed.
Future<TripDetails?> showTripSheet(BuildContext context, {Trip? trip}) {
  return showModalBottomSheet<TripDetails>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TripSheet(trip),
  );
}

class _TripSheet extends ConsumerStatefulWidget {
  const _TripSheet(this.trip);

  /// Null for a new trip.
  final Trip? trip;

  @override
  ConsumerState<_TripSheet> createState() => _TripSheetState();
}

class _TripSheetState extends ConsumerState<_TripSheet> {
  final _name = TextEditingController();
  late DateTime _today;
  late DateTimeRange _dates;

  @override
  void initState() {
    super.initState();
    _today = ref.read(tripsViewModelProvider.notifier).today;
    final trip = widget.trip;
    _name.text = trip?.name ?? '';
    _dates = DateTimeRange(
      start: trip?.start ?? DateUtils.addDaysToDate(_today, 7),
      end: trip?.end ?? DateUtils.addDaysToDate(_today, 9),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final nextYear = DateUtils.addDaysToDate(_today, 365);
    // A trip that has already started, or is far ahead, must stay selectable.
    final picked = await showDateRangePicker(
      context: context,
      firstDate: _dates.start.isBefore(_today) ? _dates.start : _today,
      lastDate: _dates.end.isAfter(nextYear) ? _dates.end : nextYear,
      initialDateRange: _dates,
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  /// A note about what the new dates mean for the trip.
  String? get _warning {
    final length = Trip.lengthOf(_dates.start, _dates.end);
    if (length > Trip.maxDays) {
      return 'A trip can be at most ${Trip.maxDays} days';
    }
    final losesDays =
        widget.trip?.days.skip(length).any((day) => day.isNotEmpty) ?? false;
    return losesDays ? 'Places on removed days move to day $length' : null;
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the view model alive while the sheet is open.
    ref.watch(tripsViewModelProvider);
    final dates = MaterialLocalizations.of(context);
    final warning = _warning;
    final complete =
        _name.text.trim().isNotEmpty &&
        Trip.lengthOf(_dates.start, _dates.end) <= Trip.maxDays;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Trip name'),
            onChanged: (_) => setState(() {}),
          ),
          ListTile(
            leading: Icon(Icons.date_range, color: context.colors.primary),
            title: Text(
              '${dates.formatMediumDate(_dates.start)} – '
              '${dates.formatMediumDate(_dates.end)}',
            ),
            subtitle: warning == null ? null : Text(warning),
            trailing: const Icon(Icons.edit_outlined),
            onTap: _pickDates,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: complete
                ? () => Navigator.pop<TripDetails>(context, (
                    name: _name.text,
                    start: _dates.start,
                    end: _dates.end,
                  ))
                : null,
            child: Text(widget.trip == null ? 'Create trip' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}
