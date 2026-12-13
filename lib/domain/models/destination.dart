import 'package:wayfern/domain/models/destination_image.dart';

/// The chip that matches everything. The app adds it before the categories.
const allCategory = 'All';

/// Used when there is no categories table.
const defaultCategories = [
  'Mountains',
  'Islands',
  'Beaches',
  'Historical',
  'City',
  'Cultural',
];

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.city,
    required this.country,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.discount,
    this.priceAfterOffer = 0,
    this.images = const [],
    required this.imageUrl,
    required this.lat,
    required this.lng,
    required this.description,
    required this.bestTime,
    required this.currency,
    required this.language,
    required this.timeZone,
    required this.tip,
  });

  /// Builds a destination from a row of the Supabase `destinations` table.
  factory Destination.fromJson(Map<String, dynamic> json) => Destination(
    id: json['id'] as String,
    name: json['name'] as String,
    city: json['city'] as String,
    country: json['country'] as String,
    category: json['category'] as String,
    // The app works these two out from the reviews table, so the columns
    // may be missing or stale.
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    reviews: (json['reviews'] as num?)?.toInt() ?? 0,
    // Worked out from the hotels here (see `withStayPrices`), so the columns
    // may be missing or stale.
    price: (json['price'] as num?)?.toInt() ?? 0,
    discount: (json['discount'] as num?)?.toInt() ?? 0,
    // The cover is the first photo in the destination_images table (see
    // `withImages`), so this column may be missing.
    imageUrl: json['image_url'] as String? ?? '',
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    description: json['description'] as String,
    bestTime: json['best_time'] as String,
    currency: json['currency'] as String,
    language: json['language'] as String,
    timeZone: json['time_zone'] as String,
    tip: json['tip'] as String,
  );

  final String id;
  final String name;
  final String city;
  final String country;
  final String category;

  /// Average of the reviews, 0 when there are none. See `withRatings`.
  final double rating;

  /// Number of reviews.
  final int reviews;

  /// The "from" price per night, in US dollars: the cheapest hotel here, or 0
  /// when there is none. See `withStayPrices`.
  final int price;

  /// The best offer among the hotels here, in percent. 0 when there is none.
  final int discount;

  /// The cheapest hotel here after its own offer, per night. 0 means "not
  /// worked out": then [price] counts. A budget is checked against this.
  final double priceAfterOffer;

  /// The cover photo: the first of [images], or the stored photo when the
  /// destination has no photo rows.
  final String imageUrl;

  /// Every photo of this place, cover first.
  final List<DestinationImage> images;
  final double lat;
  final double lng;
  final String description;
  final String bestTime;
  final String currency;
  final String language;
  final String timeZone;
  final String tip;

  Destination withRating({required double rating, required int reviews}) =>
      Destination(
        id: id,
        name: name,
        city: city,
        country: country,
        category: category,
        rating: rating,
        reviews: reviews,
        price: price,
        discount: discount,
        priceAfterOffer: priceAfterOffer,
        images: images,
        imageUrl: imageUrl,
        lat: lat,
        lng: lng,
        description: description,
        bestTime: bestTime,
        currency: currency,
        language: language,
        timeZone: timeZone,
        tip: tip,
      );

  Destination withStay({
    required int price,
    required int discount,
    double? priceAfterOffer,
  }) => Destination(
    id: id,
    name: name,
    city: city,
    country: country,
    category: category,
    rating: rating,
    reviews: reviews,
    price: price,
    discount: discount,
    priceAfterOffer: priceAfterOffer ?? price * (100 - discount) / 100,
    images: images,
    imageUrl: imageUrl,
    lat: lat,
    lng: lng,
    description: description,
    bestTime: bestTime,
    currency: currency,
    language: language,
    timeZone: timeZone,
    tip: tip,
  );

  /// A copy with its photos. The first is the cover.
  Destination withImages(List<DestinationImage> photos) => Destination(
    id: id,
    name: name,
    city: city,
    country: country,
    category: category,
    rating: rating,
    reviews: reviews,
    price: price,
    discount: discount,
    priceAfterOffer: priceAfterOffer,
    images: photos,
    imageUrl: photos.isEmpty ? imageUrl : photos.first.url,
    lat: lat,
    lng: lng,
    description: description,
    bestTime: bestTime,
    currency: currency,
    language: language,
    timeZone: timeZone,
    tip: tip,
  );

  /// What the photo slider shows: every photo, cover first. A place with only
  /// its stored photo shows that one; with none, the list is empty.
  List<DestinationImage> get photos => images.isNotEmpty
      ? images
      : [if (imageUrl.isNotEmpty) DestinationImage(url: imageUrl)];

  bool get hasReviews => reviews > 0;

  /// False when no hotel is listed here yet.
  bool get hasPrice => price > 0;

  /// The nightly price a budget is checked against: the cheapest hotel after
  /// its offer.
  double get lowestPrice =>
      priceAfterOffer > 0 ? priceAfterOffer : price.toDouble();

  String get location => city == country ? country : '$city, $country';

  String get reviewLabel =>
      reviews >= 2000 ? '${reviews ~/ 1000}K+' : '$reviews';
}
