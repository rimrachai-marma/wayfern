import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/destination_info.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/details/view_models/details_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/listings_section.dart';
import 'package:wayfern/ui/details/widgets/location_map.dart';
import 'package:wayfern/ui/details/widgets/reviews_section.dart';
import 'package:wayfern/ui/details/widgets/travel_info.dart';
import 'package:wayfern/ui/details/widgets/weather_section.dart';

class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({required this.destination, super.key});

  final Destination destination;

  Future<void> _share(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, 'Copied to clipboard');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              background: Photo(destination.imageUrl),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverList.list(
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
                const _Heading('Places to stay'),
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
        ],
      ),
      bottomNavigationBar: _BookBar(
        price: destination.price,
        onBook: () => context.push(Routes.book(destination.id)),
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
  const _BookBar({required this.price, required this.onBook});

  final int price;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$$price',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'per night',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: FilledButton(
                onPressed: onBook,
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
