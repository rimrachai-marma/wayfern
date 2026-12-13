/// What to ask Supabase for: each destination with the names it points to.
/// The city, country, category, currency and languages live in their own
/// tables, so the destination only stores links.
const destinationSelect =
    '*, cities(name), categories(name), '
    'countries(name, currencies(code, name), '
    'country_languages(sort_order, languages(name)))';

/// Turns a row with the linked tables inside it into the flat shape
/// `Destination.fromJson` reads: `city`, `country`, `category`, `currency` and
/// `language` as plain text.
///
/// Text already in the row (an older table that still has those columns) is
/// used when there is no link to read it from.
Map<String, dynamic> flattenDestinationRow(Map<String, dynamic> row) {
  final city = row['cities'] as Map<String, dynamic>?;
  final category = row['categories'] as Map<String, dynamic>?;
  final country = row['countries'] as Map<String, dynamic>?;
  final currency = country?['currencies'] as Map<String, dynamic>?;
  final languages =
      [
        ...?(country?['country_languages'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>(),
      ]..sort(
        (a, b) => ((a['sort_order'] as num?) ?? 0).compareTo(
          (b['sort_order'] as num?) ?? 0,
        ),
      );

  final flat = Map<String, dynamic>.of(row)
    ..remove('cities')
    ..remove('categories')
    ..remove('countries');

  void fill(String key, String? value) {
    if (value != null && value.isNotEmpty) flat[key] = value;
    flat[key] ??= '';
  }

  fill('city', city?['name'] as String?);
  fill('category', category?['name'] as String?);
  fill('country', country?['name'] as String?);
  fill(
    'currency',
    currency == null ? null : '${currency['name']} (${currency['code']})',
  );
  fill(
    'language',
    languages
        .map((l) => (l['languages'] as Map<String, dynamic>?)?['name'])
        .whereType<String>()
        .join(', '),
  );
  return flat;
}
