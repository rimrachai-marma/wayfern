import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_hero.dart';
import 'package:wayfern/ui/core/ui/destination_info.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/photo_carousel.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/details/view_models/details_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/listings_section.dart';
import 'package:wayfern/ui/details/widgets/location_map.dart';
import 'package:wayfern/ui/details/widgets/reviews_section.dart';
import 'package:wayfern/ui/details/widgets/travel_info.dart';
import 'package:wayfern/ui/details/widgets/weather_section.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  const DetailsScreen({required this.destination, super.key});

  final Destination destination;

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  final _stayKey = GlobalKey();

  Destination get destination => widget.destination;

  /// Scrolls down to the hotels, where every booking starts.
  void _chooseWhereToStay() {
    final target = _stayKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _share(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, 'Copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final provider = detailsViewModelProvider(destination);
    final nearby = ref.watch(provider);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            leading: const Padding(
              padding: EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: BackButton(color: AppColors.text),
              ),
            ),
            actions: [
              IconButton.filled(
                tooltip: 'Share',
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                icon: const Icon(Icons.share_outlined, color: AppColors.text),
                onPressed: () =>
                    _share(context, ref.read(provider.notifier).shareText),
              ),
              const SizedBox(width: 6),
              FavoriteButton(destination.id),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              // The cover first, then the other photos to swipe through.
              background: DestinationPhotoHero(
                id: destination.id,
                url: destination.imageUrl,
                child: PhotoCarousel(
                  photos: [
                    for (final photo in destination.photos)
                      CarouselPhoto(url: photo.url, credit: photo.credit),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingLine(destination),
                  const SizedBox(height: 8),
                  Text(
                    destination.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LocationLine(
                    '${destination.location} · ${destination.category}',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push(Routes.chat(destination.id)),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Chat with travelers'),
                  ),
                  const _Heading('About'),
                  Text(
                    destination.description,
                    style: TextStyle(
                      height: 1.55,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  KeyedSubtree(
                    key: _stayKey,
                    child: const _Heading('Places to stay'),
                  ),
                  ListingsSection(destination.id, ListingKind.hotel),
                  const _Heading('Things to do'),
                  ListingsSection(destination.id, ListingKind.activity),
                  const _Heading('Travel packages'),
                  ListingsSection(destination.id, ListingKind.package),
                  const _Heading('Getting there'),
                  ListingsSection(destination.id, ListingKind.transport),
                  const _Heading('Weather'),
                  WeatherSection(destination),
                  const _Heading('Travel information'),
                  TravelInfo(destination),
                  const _Heading('Location'),
                  LocationMap(destination),
                  const _Heading('Reviews'),
                  ReviewsSection(destination.id),
                  if (nearby.isNotEmpty) ...[
                    _Heading('More in ${destination.country}'),
                    for (final place in nearby)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DestinationTile(place.destination),
                            const SizedBox(height: 4),
                            Text(
                              '${place.distanceKm} km away',
                              style: TextStyle(
                                color: context.colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BookBar(
        destination: destination,
        onChoose: _chooseWhereToStay,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({required this.destination, required this.onChoose});

  final Destination destination;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    // A solid bar: nothing from the page shows through it.
    return Material(
      color: context.colors.surface,
      elevation: 8,
      shadowColor: Colors.black,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (destination.hasPrice) ...[
                      Text(
                        'From \$${destination.price}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        destination.discount > 0
                            ? 'per night · up to ${destination.discount}% off'
                            : 'per night',
                        style: TextStyle(
                          color: context.colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ] else
                      Text(
                        'Prices coming soon',
                        style: TextStyle(
                          color: context.colors.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // As wide as its words, on one line, so a narrow phone keeps the
              // room for the price.
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 54),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                onPressed: destination.hasPrice ? onChoose : null,
                child: const Text(
                  'Choose a stay',
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
