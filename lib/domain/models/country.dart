/// A row of the Supabase `countries` table, as far as the app needs it.
///
/// Currency and languages live in their own tables; the database copies them
/// onto each destination, so the app does not read them here.
class Country {
  const Country({
    required this.name,
    required this.imageUrl,
    this.sortOrder = 0,
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    name: json['name'] as String,
    imageUrl: json['image_url'] as String?,
    sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  );

  final String name;

  /// Null until one is added; the first destination's photo is used instead.
  final String? imageUrl;

  /// Smaller numbers come first.
  final int sortOrder;
}
