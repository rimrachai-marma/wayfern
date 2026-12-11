import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/bookings/view_models/bookings_viewmodel.dart';
import 'package:wayfern/ui/bookings/widgets/booking_card.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  Future<void> _cancel(BuildContext context, WidgetRef ref, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    final saved = await ref.read(bookingsViewModelProvider.notifier).cancel(id);
    if (!saved && context.mounted) {
      showMessage(context, 'Could not cancel. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: Consumer(
        builder: (context, ref, _) {
          final items = ref.watch(bookingsViewModelProvider);
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.luggage_outlined,
              title: 'No bookings yet',
              message: 'Pick a destination and tap Book Now.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => BookingCard(
              items[i],
              onCancel: () => _cancel(context, ref, items[i].booking.id),
            ),
          );
        },
      ),
    );
  }
}
