import 'package:wayfern/domain/models/offer.dart';

/// Source of the offers an admin has set up.
abstract class OfferRepository {
  /// The offers that are switched on. The list is replaced, never changed,
  /// when new offers are loaded.
  List<Offer> get offers;

  Future<void> load();
}
