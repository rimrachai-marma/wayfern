import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
import 'package:wayfern/ui/trips/view_models/trip_viewmodel.dart';

/// Returns the id of the chosen destination, or null if closed.
Future<String?> showPlacePicker(
  BuildContext context,
  List<PlaceChoice> choices,
) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SizedBox(
      height: 480,
      child: choices.isEmpty
          ? const Center(child: Text('Every place is already on this day.'))
          : ListView(
              children: [
                for (final (:destination, :saved) in choices)
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Photo(destination.imageUrl, width: 52, height: 52),
                    ),
                    title: Text(destination.name),
                    subtitle: Text(destination.location),
                    trailing: saved
                        ? const Icon(
                            Icons.favorite,
                            color: AppColors.alert,
                            semanticLabel: 'Saved',
                          )
                        : null,
                    onTap: () => Navigator.pop(context, destination.id),
                  ),
              ],
            ),
    ),
  );
}
