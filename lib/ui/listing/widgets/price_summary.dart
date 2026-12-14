import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/quote.dart';
import 'package:wayfern/utils/formatters.dart';

class PriceSummary extends StatelessWidget {
  const PriceSummary(this.quote, {super.key});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Line(
          '\$${quote.pricePerNight} × ${pluralize(quote.nights, 'night')} × '
          '${pluralize(quote.rooms, 'room')}',
          formatMoney(quote.subtotal),
        ),
        if (quote.offer > 0)
          _Line(
            '${quote.discountPercent}% offer',
            '−${formatMoney(quote.offer)}',
          ),
        if (quote.hasCoupon)
          _Line('Coupon', '−${formatMoney(quote.couponSaving)}'),
        _Line('Taxes and fees (12%)', formatMoney(quote.taxes)),
        const Divider(),
        _Line('Total', formatMoney(quote.total), bold: true),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: bold ? 18 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
