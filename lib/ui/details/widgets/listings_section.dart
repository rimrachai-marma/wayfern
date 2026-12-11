import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/ui/booking/widgets/listing_sheet.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/details/view_models/listings_viewmodel.dart';

/// The hotels or activities at a destination.
class ListingsSection extends ConsumerWidget {
  const ListingsSection(this.destinationId, this.kind, {super.key});

  final String destinationId;
  final ListingKind kind;

  Future<void> _open(BuildContext context, Listing listing) async {
    final booked = await showListingSheet(context, listing);
    if (booked == null || !context.mounted) return;
    showMessage(
      context,
      booked
          ? '${listing.name} is saved under Bookings'
          : 'Could not save. Check your internet and try again.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(
      listingsProvider((destinationId: destinationId, kind: kind)),
    );
    return Column(
      children: [
        for (final listing in listings)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              tileColor: context.colors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Icon(
                listing.isHotel
                    ? Icons.hotel_outlined
                    : Icons.local_activity_outlined,
                color: context.colors.primary,
              ),
              title: Text(listing.name),
              subtitle: Text('★ ${listing.rating}'),
              trailing: Text(
                '\$${listing.price}\n${listing.priceUnit}',
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 13),
              ),
              onTap: () => _open(context, listing),
            ),
          ),
      ],
    );
  }
}
