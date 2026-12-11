import 'package:wayfern/domain/models/destination.dart';

enum SortBy { popularity, rating, price }

/// Filters by text, category and budget, then sorts.
List<Destination> searchDestinations(
  List<Destination> all, {
  String query = '',
  String category = allCategory,
  double maxPrice = double.infinity,
  SortBy sort = SortBy.popularity,
}) {
  final needle = query.trim().toLowerCase();
  final results = all.where((d) {
    final text = '${d.name} ${d.city} ${d.country} ${d.category}';
    final matchesText = needle.isEmpty || text.toLowerCase().contains(needle);
    final matchesCategory = category == allCategory || d.category == category;
    return matchesText && matchesCategory && d.price <= maxPrice;
  }).toList();

  return results..sort(
    (a, b) => switch (sort) {
      SortBy.popularity => b.reviews.compareTo(a.reviews),
      SortBy.rating => b.rating.compareTo(a.rating),
      SortBy.price => a.price.compareTo(b.price),
    },
  );
}
