import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';

class OfferBadge extends StatelessWidget {
  const OfferBadge(this.percent, {super.key});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$percent% Off', style: const TextStyle(fontSize: 12)),
    );
  }
}

class RatingLine extends StatelessWidget {
  const RatingLine(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: AppColors.star),
        const SizedBox(width: 4),
        Text(
          '${destination.rating}',
          style: const TextStyle(
            color: AppColors.star,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        Text(
          ' (${destination.reviewLabel})',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    );
  }
}

class LocationLine extends StatelessWidget {
  const LocationLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 17,
          color: AppColors.muted,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
