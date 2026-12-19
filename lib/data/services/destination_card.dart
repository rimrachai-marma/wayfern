import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/destination_image.dart';

/// Turns a row of the `destination_cards` view (supabase/destination_images.sql)
/// into a destination. The database has already worked out the rating, the
/// review count, the "from" price, the best offer and the photos, so nothing
/// is calculated here.
Destination destinationFromCard(Map<String, dynamic> row) =>
    Destination.fromJson(row)
        .withImages([
          for (final photo in row['photos'] as List<dynamic>? ?? const [])
            DestinationImage.fromJson(photo as Map<String, dynamic>),
        ])
        .withStay(
          price: (row['price'] as num).toInt(),
          discount: (row['discount'] as num).toInt(),
          priceAfterOffer: (row['price_after_offer'] as num).toDouble(),
        );
