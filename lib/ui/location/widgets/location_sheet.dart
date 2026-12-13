import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/location/view_models/location_picker_viewmodel.dart';

/// Lets the user search for a city or go back to the device location.
/// [locationIsOff] explains why the sheet opened by itself.
Future<void> showLocationPicker(
  BuildContext context, {
  bool locationIsOff = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LocationSheet(locationIsOff: locationIsOff),
  );
}

class _LocationSheet extends ConsumerWidget {
  const _LocationSheet({required this.locationIsOff});

  final bool locationIsOff;

  Future<void> _useCurrent(BuildContext context, WidgetRef ref) async {
    final found = await ref
        .read(locationPickerViewModelProvider.notifier)
        .useCurrentLocation();
    if (found && context.mounted) Navigator.pop(context);
  }

  void _choose(BuildContext context, WidgetRef ref, UserLocation place) {
    unawaited(ref.read(locationPickerViewModelProvider.notifier).choose(place));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(locationPickerViewModelProvider);
    final viewModel = ref.read(locationPickerViewModelProvider.notifier);
    final message = state.message;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        // Leaves room above to tap the sheet away on a short screen.
        height: math.min(
          locationIsOff ? 560 : 440,
          MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          children: [
            if (locationIsOff)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  children: [
                    Text(
                      'Where are you?',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Location is off. Search for your city to see places '
                      'near you.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Not now'),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                textInputAction: TextInputAction.search,
                onSubmitted: viewModel.search,
                decoration: const InputDecoration(
                  hintText: 'Type a city and press Enter',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.my_location, color: context.colors.primary),
              title: const Text('Use my current location'),
              onTap: () => _useCurrent(context, ref),
            ),
            const Divider(height: 1),
            if (state.isBusy) const LinearProgressIndicator(),
            if (message != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(message, textAlign: TextAlign.center),
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final place in state.results)
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(place.label),
                      onTap: () => _choose(context, ref, place),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
