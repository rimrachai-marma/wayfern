import 'package:wayfern/domain/models/destination.dart';

enum SortBy { popularity, rating, price }

/// Filters by text, category and budget (the price after offers), then sorts.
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
    // A budget needs a price: a place with no hotel listed is left out.
    final matchesBudget =
        maxPrice == double.infinity ||
        (d.hasPrice && d.lowestPrice <= maxPrice);
    return matchesText && matchesCategory && matchesBudget;
  }).toList();

  return results..sort(
    (a, b) => switch (sort) {
      SortBy.popularity => b.reviews.compareTo(a.reviews),
      SortBy.rating => b.rating.compareTo(a.rating),
      // Places with no price yet go last.
      SortBy.price => (a.hasPrice ? a.lowestPrice : 1e9).compareTo(
        b.hasPrice ? b.lowestPrice : 1e9,
      ),
    },
  );
}
