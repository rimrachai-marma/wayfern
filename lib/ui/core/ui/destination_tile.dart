import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_info.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// Wide card used in lists and on the map.
class DestinationTile extends StatelessWidget {
  const DestinationTile(
    this.destination, {
    super.key,
    this.onOpen,
    this.tappable = true,
  });

  final Destination destination;

  /// Called just before the details screen opens.
  final VoidCallback? onOpen;
  final bool tappable;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tappable
            ? () {
                onOpen?.call();
                context.push(Routes.destination(destination.id));
              }
            : null,
        child: SizedBox(
          height: 144,
          child: Row(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Photo(destination.imageUrl, width: 134, height: 144),
                  ),
                  if (destination.discount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: OfferBadge(destination.discount),
                    ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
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
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FavoriteButton(destination.id),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
