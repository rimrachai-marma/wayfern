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

/// Tall card used in the horizontal lists.
class DestinationCard extends StatefulWidget {
  const DestinationCard(this.destination, {super.key});

  final Destination destination;

  @override
  State<DestinationCard> createState() => _DestinationCardState();
}

class _DestinationCardState extends State<DestinationCard> {
  /// Tells the photo heroes which card was tapped.
  final _owner = Object();

  void _open() {
    DestinationPhotoHero.claim(_owner);
    unawaited(context.push(Routes.destination(widget.destination.id)));
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    return FadeIn(
      child: Container(
        width: 270,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _open,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                          width: 270,
                          height: 188,
                        ),
                      ),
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
      ),
    );
  }
}
