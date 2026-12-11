import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/quote.dart';
import 'package:wayfern/ui/booking/view_models/booking_viewmodel.dart';
import 'package:wayfern/ui/booking/widgets/counter_row.dart';
import 'package:wayfern/ui/booking/widgets/price_summary.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/utils/formatters.dart';

/// Stay booking with price breakdown. No real payment is taken.
class BookingScreen extends StatefulWidget {
  const BookingScreen({required this.viewModel, super.key});

  final BookingViewModel viewModel;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _coupon = TextEditingController();

  BookingViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateUtils.addDaysToDate(today, 365),
      initialDateRange: DateTimeRange(
        start: _viewModel.checkIn,
        end: _viewModel.checkOut,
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
    await _viewModel.confirm.execute();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: AppColors.primary,
          size: 48,
        ),
        title: const Text('Booking confirmed'),
        content: Text(
          'Your stay at ${_viewModel.destination.name} is saved under '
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
    return Scaffold(
      appBar: AppBar(title: const Text('Book your stay')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_viewModel, _viewModel.confirm]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DestinationTile(_viewModel.destination, tappable: false),
            const SizedBox(height: 16),
            ListTile(
              tileColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              leading: const Icon(Icons.date_range, color: AppColors.primary),
              title: Text(
                '${dates.formatMediumDate(_viewModel.checkIn)} – '
                '${dates.formatMediumDate(_viewModel.checkOut)}',
              ),
              subtitle: Text(pluralize(_viewModel.nights, 'night')),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _pickDates,
            ),
            CounterRow(
              label: 'Guests',
              value: _viewModel.guests,
              max: BookingViewModel.maxGuests,
              onChanged: _viewModel.setGuests,
            ),
            CounterRow(
              label: 'Rooms',
              value: _viewModel.rooms,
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
            PriceSummary(_viewModel.quote),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _viewModel.confirm.running ? null : _confirm,
              child: const Text('Confirm booking'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Demo booking. No payment is taken.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
