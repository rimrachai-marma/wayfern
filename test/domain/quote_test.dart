import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/domain/models/quote.dart';

void main() {
  test('applies offer, coupon and tax', () {
    const quote = Quote(
      pricePerNight: 100,
      nights: 2,
      rooms: 1,
      discountPercent: 20,
      coupon: ' wayfern10 ',
    );

    // 200 - 40 offer - 16 coupon = 144, plus 12% tax.
    expect(quote.total, closeTo(161.28, 0.001));
  });
}
