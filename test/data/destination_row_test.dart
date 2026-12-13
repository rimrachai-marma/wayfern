import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/destination_row.dart';

void main() {
  test('reads city, country, category, currency and languages from links', () {
    final flat = flattenDestinationRow({
      'id': 'bali',
      'cities': {'name': 'Bali'},
      'categories': {'name': 'Islands'},
      'countries': {
        'name': 'Indonesia',
        'currencies': {'code': 'IDR', 'name': 'Indonesian rupiah'},
        'country_languages': [
          {
            'sort_order': 2,
            'languages': {'name': 'Balinese'},
          },
          {
            'sort_order': 1,
            'languages': {'name': 'Indonesian'},
          },
        ],
      },
    });

    expect(flat['city'], 'Bali');
    expect(flat['category'], 'Islands');
    expect(flat['country'], 'Indonesia');
    expect(flat['currency'], 'Indonesian rupiah (IDR)');
    expect(flat['language'], 'Indonesian, Balinese');
    expect(flat.containsKey('cities'), isFalse);
    expect(flat.containsKey('countries'), isFalse);
    expect(flat['id'], 'bali');
  });

  test('an unlinked destination gets empty text, not a crash', () {
    final flat = flattenDestinationRow({'id': 'x'});

    expect(flat['city'], '');
    expect(flat['country'], '');
    expect(flat['category'], '');
    expect(flat['currency'], '');
    expect(flat['language'], '');
  });

  test('keeps text from an older table that still has the columns', () {
    final flat = flattenDestinationRow({'id': 'x', 'city': 'Paris'});

    expect(flat['city'], 'Paris');
  });
}
