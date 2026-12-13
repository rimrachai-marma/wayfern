import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/map_layers.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';

/// Small map with the coordinates underneath. It does not move; tapping it
/// opens the device's map app.
class LocationMap extends ConsumerWidget {
  const LocationMap(this.destination, {super.key});

  final Destination destination;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final opened = await ref
        .read(mapServiceProvider)
        .open(
          lat: destination.lat,
          lng: destination.lng,
          name: destination.name,
        );
    if (!opened && context.mounted) {
      showMessage(context, 'No map app could open this place.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = LatLng(destination.lat, destination.lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 180,
            // The tap layer sits over the map, so the map can't swallow taps.
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 9,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    osmTileLayer(),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.location_on,
                            size: 40,
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const MapCredit(),
                  ],
                ),
                Semantics(
                  button: true,
                  label: 'Open ${destination.name} in maps',
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: () => unawaited(_open(context, ref))),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${destination.lat.toStringAsFixed(4)}, '
          '${destination.lng.toStringAsFixed(4)} · Tap the map to open it',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
