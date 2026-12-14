import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/listing/view_models/listing_viewmodel.dart';
import 'package:wayfern/ui/listing/widgets/counter_row.dart';
import 'package:wayfern/ui/listing/widgets/price_summary.dart';
import 'package:wayfern/utils/formatters.dart';

/// Books a hotel or activity. Returns true once booked, false if saving failed
/// and null if the sheet was just closed.
Future<bool?> showListingSheet(BuildContext context, Listing listing) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ListingSheet(listing),
  );
}

class _ListingSheet extends ConsumerWidget {
  const _ListingSheet(this.listing);

  final Listing listing;

  Future<void> _pickDates(BuildContext context, WidgetRef ref) async {
    final provider = listingViewModelProvider(listing);
    final state = ref.read(provider);
    final today = DateUtils.dateOnly(DateTime.now());
    final lastDate = DateUtils.addDaysToDate(today, 365);
    if (!listing.isHotel) {
      final day = await showDatePicker(
        context: context,
        firstDate: today,
        lastDate: lastDate,
        initialDate: state.checkIn,
      );
      if (day != null && context.mounted) {
        ref.read(provider.notifier).setDay(day);
      }
      return;
    }
    final stay = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(
        start: state.checkIn,
        end: state.checkOut,
      ),
    );
    if (stay == null || !context.mounted) return;
    if (!ref.read(provider.notifier).setStay(stay.start, stay.end)) {
      showMessage(context, 'Choose at least one night');
    }
  }

  Future<void> _book(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(listingViewModelProvider(listing).notifier)
        .book();
    if (context.mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = listingViewModelProvider(listing);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final dates = MaterialLocalizations.of(context);
    final muted = TextStyle(color: context.colors.onSurfaceVariant);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              listing.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '\$${listing.price} ${listing.priceUnit}'
              '${listing.discount > 0 ? ' · ${listing.discount}% off' : ''}',
              style: muted,
            ),
            const SizedBox(height: 8),
            Text(listing.description, style: muted),
            if (listing.isPackage) ...[
              const SizedBox(height: 12),
              for (final (i, step) in listing.itinerary.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('Day ${i + 1}: $step'),
                ),
            ],
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.date_range, color: context.colors.primary),
              title: Text(
                listing.isHotel || listing.isPackage
                    ? '${dates.formatMediumDate(state.checkIn)} – '
                          '${dates.formatMediumDate(state.endDate)}'
                    : dates.formatMediumDate(state.checkIn),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _pickDates(context, ref),
            ),
            CounterRow(
              label: listing.isHotel ? 'Guests' : 'People',
              value: state.guests,
              max: state.guestLimit,
              onChanged: viewModel.setGuests,
            ),
            if (listing.isHotel) ...[
              CounterRow(
                label: 'Rooms',
                value: state.rooms,
                max: ListingViewModel.maxRooms,
                min: state.minRooms,
                hint: 'Up to ${listing.maxGuestsPerRoom} guests per room',
                onChanged: viewModel.setRooms,
              ),
              PriceSummary(state.quote),
            ] else
              Text(
                'Total ${formatMoney(state.total)}',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.isSaving ? null : () => _book(context, ref),
              child: const Text('Confirm booking'),
            ),
            const SizedBox(height: 8),
            Text(
              'Demo booking. No payment is taken.',
              textAlign: TextAlign.center,
              style: muted.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
