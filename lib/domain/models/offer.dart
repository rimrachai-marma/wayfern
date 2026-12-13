import 'package:wayfern/domain/models/listing.dart';

/// Who an offer is for.
enum OfferScope { all, country, destination }

/// A percentage off, set in one place instead of on every listing: for every
/// place, for one country, or for one destination, between two dates.
class Offer {
  const Offer({
    required this.name,
    required this.percent,
    required this.scope,
    this.countryName,
    this.destinationId,
    this.kind,
    this.startsOn,
    this.endsOn,
  });

  /// Builds an offer from a row of the Supabase `offers` table. The country
  /// name comes from the joined `countries` row.
  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
    name: json['name'] as String,
    percent: (json['percent'] as num).toInt(),
    scope: OfferScope.values.byName(json['scope'] as String),
    countryName:
        (json['countries'] as Map<String, dynamic>?)?['name'] as String?,
    destinationId: json['destination_id'] as String?,
    kind: json['kind'] == null
        ? null
        : ListingKind.values.byName(json['kind'] as String),
    startsOn: _date(json['starts_on']),
    endsOn: _date(json['ends_on']),
  );

  final String name;
  final int percent;
  final OfferScope scope;

  /// For [OfferScope.country].
  final String? countryName;

  /// For [OfferScope.destination].
  final String? destinationId;

  /// The kind of listing it is for. Empty means every kind.
  final ListingKind? kind;

  /// First and last day it runs, both included. Empty means no limit.
  final DateTime? startsOn;
  final DateTime? endsOn;

  /// Whether the offer is running on [day].
  bool runsOn(DateTime day) {
    final today = DateTime(day.year, day.month, day.day);
    if (startsOn != null && today.isBefore(startsOn!)) return false;
    if (endsOn != null && today.isAfter(endsOn!)) return false;
    return true;
  }

  /// Whether the offer covers a destination, given the country it is in.
  bool appliesTo({
    required String destinationId,
    required String? country,
    required ListingKind kind,
  }) {
    if (this.kind != null && this.kind != kind) return false;
    return switch (scope) {
      OfferScope.all => true,
      OfferScope.country =>
        country != null &&
            countryName != null &&
            country.toLowerCase() == countryName!.toLowerCase(),
      OfferScope.destination => this.destinationId == destinationId,
    };
  }
}

DateTime? _date(Object? value) {
  if (value is! String) return null;
  final parsed = DateTime.tryParse(value);
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}
