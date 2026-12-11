/// Categories shown as filter chips. The first one matches everything.
const allCategory = 'All';
const destinationCategories = [
  allCategory,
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
    rating: (json['rating'] as num).toDouble(),
    reviews: (json['reviews'] as num).toInt(),
    price: (json['price'] as num).toInt(),
    discount: (json['discount'] as num).toInt(),
    imageUrl: json['image_url'] as String,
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
  final double rating;
  final int reviews;

  /// Price per room per night, in US dollars.
  final int price;

  /// Percentage off, 0 when there is no offer.
  final int discount;
  final String imageUrl;
  final double lat;
  final double lng;
  final String description;
  final String bestTime;
  final String currency;
  final String language;
  final String timeZone;
  final String tip;

  String get location => city == country ? country : '$city, $country';

  String get reviewLabel =>
      reviews >= 2000 ? '${reviews ~/ 1000}K+' : '$reviews';
}
