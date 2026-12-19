import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/category_chips.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/map_layers.dart';
import 'package:wayfern/ui/location/widgets/location_sheet.dart';
import 'package:wayfern/ui/map/view_models/map_viewmodel.dart';
import 'package:wayfern/ui/map/widgets/map_pin.dart';
import 'package:wayfern/ui/map/widgets/my_location_dot.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();

  MapViewModel get _viewModel => ref.read(mapViewModelProvider.notifier);

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _centerOnSelected() {
    final selected = ref.read(mapViewModelProvider).selected;
    if (selected != null) _map.move(LatLng(selected.lat, selected.lng), 8);
  }

  void _select(String id) {
    _viewModel.select(id);
    _centerOnSelected();
  }

  Future<void> _filter({String? query, String? category}) async {
    await _viewModel.filter(query: query, category: category);
    if (mounted) _centerOnSelected();
  }

  /// Without a location yet, asks for one instead.
  void _goToMe() {
    final me = ref.read(mapUserLocationProvider);
    if (me == null) {
      unawaited(showLocationPicker(context, locationIsOff: true));
    } else {
      _map.move(LatLng(me.lat, me.lng), 11);
    }
  }

  Marker _marker(Destination destination, {required bool active}) => Marker(
    point: LatLng(destination.lat, destination.lng),
    width: 130,
    height: 40,
    child: GestureDetector(
      onTap: () => _select(destination.id),
      child: MapPin(destination.name, active: active),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(mapViewModelProvider);
          final selected = state.selected;
          final me = ref.watch(mapUserLocationProvider);
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: LatLng(48.2, 1.8),
                  initialZoom: 6,
                ),
                children: [
                  osmTileLayer(),
                  MarkerLayer(
                    markers: [
                      for (final d in state.visible)
                        if (d.id != selected?.id) _marker(d, active: false),
                      // Drawn last so the selected pin stays on top.
                      if (selected != null) _marker(selected, active: true),
                      if (me != null)
                        Marker(
                          point: LatLng(me.lat, me.lng),
                          width: 36,
                          height: 36,
                          // Taps go through to a pin underneath.
                          child: const IgnorePointer(child: MyLocationDot()),
                        ),
                    ],
                  ),
                  const MapCredit(alignment: Alignment.centerRight),
                ],
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: TextField(
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) =>
                            unawaited(_filter(query: value)),
                        decoration: const InputDecoration(
                          hintText: 'Search the map',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                    CategoryChips(
                      selected: state.category,
                      onSelected: (value) =>
                          unawaited(_filter(category: value)),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: FloatingActionButton.small(
                          heroTag: 'myLocation',
                          tooltip: 'My location',
                          onPressed: _goToMe,
                          child: const Icon(Icons.my_location),
                        ),
                      ),
                    ),
                    if (selected != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: Column(
                          children: [
                            DestinationTile(selected),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () =>
                                  context.push(Routes.destination(selected.id)),
                              child: const Text('See Details'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
