import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/quote.dart';
import 'package:wayfern/ui/booking/view_models/booking_viewmodel.dart';
import 'package:wayfern/ui/booking/widgets/counter_row.dart';
import 'package:wayfern/ui/booking/widgets/price_summary.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/utils/formatters.dart';

/// Stay booking with price breakdown. No real payment is taken.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({required this.destination, super.key});

  final Destination destination;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _coupon = TextEditingController();

  BookingViewModel get _viewModel =>
      ref.read(bookingViewModelProvider(widget.destination).notifier);

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final state = ref.read(bookingViewModelProvider(widget.destination));
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateUtils.addDaysToDate(today, 365),
      initialDateRange: DateTimeRange(
        start: state.checkIn,
        end: state.checkOut,
      ),
    );
    if (picked == null) return;
    if (!_viewModel.setDates(picked.start, picked.end) && mounted) {
      showMessage(context, 'Choose at least one night');
    }
  }

  void _applyCoupon() {
    final accepted = _viewModel.applyCoupon(_coupon.text);
    showMessage(
      context,
      accepted ? 'Coupon applied' : 'That coupon is not valid',
    );
  }

  Future<void> _confirm() async {
    final saved = await _viewModel.confirm();
    if (!mounted) return;
    if (!saved) {
      showMessage(
        context,
        'Could not save. Check your internet and try again.',
      );
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        icon: Icon(Icons.check_circle, color: context.colors.primary, size: 48),
        title: const Text('Booking confirmed'),
        content: Text(
          'Your stay at ${widget.destination.name} is saved under '
          'Bookings.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final state = ref.watch(bookingViewModelProvider(widget.destination));
    return Scaffold(
      appBar: AppBar(title: const Text('Book your stay')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DestinationTile(widget.destination, tappable: false),
          const SizedBox(height: 16),
          ListTile(
            tileColor: context.colors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            leading: Icon(Icons.date_range, color: context.colors.primary),
            title: Text(
              '${dates.formatMediumDate(state.checkIn)} – '
              '${dates.formatMediumDate(state.checkOut)}',
            ),
            subtitle: Text(pluralize(state.nights, 'night')),
            trailing: const Icon(Icons.edit_outlined),
            onTap: _pickDates,
          ),
          CounterRow(
            label: 'Guests',
            value: state.guests,
            max: BookingViewModel.maxGuests,
            onChanged: _viewModel.setGuests,
          ),
          CounterRow(
            label: 'Rooms',
            value: state.rooms,
            max: BookingViewModel.maxRooms,
            onChanged: _viewModel.setRooms,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _coupon,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'Coupon code (try ${Quote.couponCode})',
              suffixIcon: TextButton(
                onPressed: _applyCoupon,
                child: const Text('Apply'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          PriceSummary(state.quote),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: state.isSaving ? null : _confirm,
            child: const Text('Confirm booking'),
          ),
          const SizedBox(height: 8),
          Text(
            'Demo booking. No payment is taken.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
