import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_info.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// Tall card used in the horizontal lists.
class DestinationCard extends StatelessWidget {
  const DestinationCard(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(Routes.destination(destination.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Photo(destination.imageUrl, width: 270, height: 188),
                  ),
                  if (destination.discount > 0)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: OfferBadge(destination.discount),
                    ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: FavoriteButton(destination.id),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RatingLine(destination),
                    const SizedBox(height: 6),
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LocationLine(destination.location),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
