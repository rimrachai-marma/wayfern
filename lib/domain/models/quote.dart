/// Price breakdown for a stay.
class Quote {
  const Quote({
    required this.pricePerNight,
    required this.nights,
    required this.rooms,
    required this.discountPercent,
    this.coupon,
  });

  static const couponCode = 'WAYFERN10';
  static const taxRate = 0.12;

  static bool isValidCoupon(String? code) =>
      code?.trim().toUpperCase() == couponCode;

  final int pricePerNight;
  final int nights;
  final int rooms;
  final int discountPercent;
  final String? coupon;

  double get subtotal => (pricePerNight * nights * rooms).toDouble();
  double get offer => subtotal * discountPercent / 100;
  bool get hasCoupon => isValidCoupon(coupon);
  double get couponSaving => hasCoupon ? (subtotal - offer) * 0.10 : 0;
  double get taxes => (subtotal - offer - couponSaving) * taxRate;
  double get total => subtotal - offer - couponSaving + taxes;
}
