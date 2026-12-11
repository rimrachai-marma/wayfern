import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/bookings/view_models/bookings_viewmodel.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
import 'package:wayfern/utils/formatters.dart';

class BookingCard extends StatelessWidget {
  const BookingCard(this.item, {required this.onCancel, super.key});

  final BookingItem item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final (:booking, :destination) = item;
    final dates = MaterialLocalizations.of(context);
    final detail = TextStyle(
      color: context.colors.onSurfaceVariant,
      fontSize: 13,
    );
    final status = booking.cancelled ? 'Cancelled' : 'Confirmed';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (destination != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Photo(destination.imageUrl, width: 72, height: 72),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.listingName ?? destination?.name ?? 'Destination',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (booking.listingName != null && destination != null)
                      Text(destination.name, style: detail),
                    const SizedBox(height: 4),
                    Text(
                      booking.checkIn == booking.checkOut
                          ? dates.formatShortDate(booking.checkIn)
                          : '${dates.formatShortDate(booking.checkIn)} – '
                                '${dates.formatShortDate(booking.checkOut)}',
                      style: detail,
                    ),
                    Text(
                      // Activities and packages have no rooms.
                      booking.rooms == 0
                          ? 'People: ${booking.guests}'
                          : 'Guests: ${booking.guests} · '
                                'Rooms: ${booking.rooms}',
                      style: detail,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatMoney(booking.total)} · $status',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: booking.cancelled
                        ? AppColors.alert
                        : context.colors.primary,
                  ),
                ),
              ),
              if (!booking.cancelled)
                TextButton(onPressed: onCancel, child: const Text('Cancel')),
            ],
          ),
        ],
      ),
    );
  }
}
