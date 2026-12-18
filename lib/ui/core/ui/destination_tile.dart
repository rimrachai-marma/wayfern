import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_hero.dart';
import 'package:wayfern/ui/core/ui/destination_info.dart';
import 'package:wayfern/ui/core/ui/fade_in.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// Wide card used in lists and on the map.
class DestinationTile extends StatefulWidget {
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
  State<DestinationTile> createState() => _DestinationTileState();
}

class _DestinationTileState extends State<DestinationTile> {
  /// Tells the photo heroes which card was tapped.
  final _owner = Object();

  void _open() {
    widget.onOpen?.call();
    DestinationPhotoHero.claim(_owner);
    unawaited(context.push(Routes.destination(widget.destination.id)));
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    return FadeIn(
      child: Material(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.tappable ? _open : null,
          child: SizedBox(
            height: 144,
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: DestinationPhotoHero(
                        id: destination.id,
                        url: destination.imageUrl,
                        owner: _owner,
                        child: Photo(
                          destination.imageUrl,
                          width: 134,
                          height: 144,
                        ),
                      ),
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
      ),
    );
  }
}
