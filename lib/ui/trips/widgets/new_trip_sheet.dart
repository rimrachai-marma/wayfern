import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/trip.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/trips/view_models/trips_viewmodel.dart';

/// Asks for a name and dates. Returns the new trip's id, or null if closed.
Future<String?> showNewTripSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _NewTripSheet(),
  );
}

class _NewTripSheet extends ConsumerStatefulWidget {
  const _NewTripSheet();

  @override
  ConsumerState<_NewTripSheet> createState() => _NewTripSheetState();
}

class _NewTripSheetState extends ConsumerState<_NewTripSheet> {
  final _name = TextEditingController();
  late DateTimeRange _dates;

  @override
  void initState() {
    super.initState();
    final today = ref.read(tripsViewModelProvider.notifier).today;
    _dates = DateTimeRange(
      start: DateUtils.addDaysToDate(today, 7),
      end: DateUtils.addDaysToDate(today, 9),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final today = ref.read(tripsViewModelProvider.notifier).today;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateUtils.addDaysToDate(today, 365),
      initialDateRange: _dates,
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the view model alive while the sheet is open.
    ref.watch(tripsViewModelProvider);
    final dates = MaterialLocalizations.of(context);
    final tooLong = _dates.duration.inDays >= Trip.maxDays;
    final complete = _name.text.trim().isNotEmpty && !tooLong;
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
            subtitle: tooLong
                ? const Text('A trip can be at most ${Trip.maxDays} days')
                : null,
            trailing: const Icon(Icons.edit_outlined),
            onTap: _pickDates,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: complete
                ? () => Navigator.pop(
                    context,
                    ref
                        .read(tripsViewModelProvider.notifier)
                        .create(
                          name: _name.text,
                          start: _dates.start,
                          end: _dates.end,
                        ),
                  )
                : null,
            child: const Text('Create trip'),
          ),
        ],
      ),
    );
  }
}
