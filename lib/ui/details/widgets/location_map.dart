import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/map_layers.dart';

/// Small non-interactive map with the coordinates underneath.
class LocationMap extends StatelessWidget {
  const LocationMap(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(destination.lat, destination.lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 180,
            child: FlutterMap(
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
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${destination.lat.toStringAsFixed(4)}, '
          '${destination.lng.toStringAsFixed(4)}',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
