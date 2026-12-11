import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/location/view_models/location_picker_viewmodel.dart';

/// Lets the user search for a city or go back to the device location.
Future<void> showLocationPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChangeNotifierProvider(
      create: (c) => LocationPickerViewModel(locationRepository: c.read()),
      child: const _LocationSheet(),
    ),
  );
}

class _LocationSheet extends StatelessWidget {
  const _LocationSheet();

  Future<void> _useCurrent(BuildContext context) async {
    final found = await context
        .read<LocationPickerViewModel>()
        .useCurrentLocation();
    if (found && context.mounted) Navigator.pop(context);
  }

  void _choose(BuildContext context, UserLocation place) {
    unawaited(context.read<LocationPickerViewModel>().choose(place));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LocationPickerViewModel>();
    final message = viewModel.message;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: 440,
        child: Column(
          children: [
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
              leading: const Icon(Icons.my_location, color: AppColors.primary),
              title: const Text('Use my current location'),
              onTap: () => _useCurrent(context),
            ),
            const Divider(height: 1),
            if (viewModel.isBusy) const LinearProgressIndicator(),
            if (message != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(message, textAlign: TextAlign.center),
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final place in viewModel.results)
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(place.label),
                      onTap: () => _choose(context, place),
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
