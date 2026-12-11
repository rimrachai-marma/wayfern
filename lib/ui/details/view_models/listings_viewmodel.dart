import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/listing.dart';

typedef ListingsArgs = ({String destinationId, ListingKind kind});

final listingsProvider = Provider.autoDispose
    .family<List<Listing>, ListingsArgs>(
      (ref, args) => ref
          .watch(listingRepositoryProvider)
          .forDestination(args.destinationId, args.kind),
    );
