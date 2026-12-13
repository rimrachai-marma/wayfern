import 'package:wayfern/data/repositories/offer/offer_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/offer.dart';

/// Demo mode: each sample destination keeps the offer it always had.
class OfferRepositoryLocal extends OfferRepository {
  @override
  final List<Offer> offers = [
    for (final d in sampleDestinations)
      if (d.discount > 0)
        Offer(
          name: 'Offer on ${d.name}',
          percent: d.discount,
          scope: OfferScope.destination,
          destinationId: d.id,
        ),
  ];

  @override
  Future<void> load() async {}
}
