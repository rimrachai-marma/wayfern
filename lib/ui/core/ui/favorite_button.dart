import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/ui/heart_icon.dart';
import 'package:wayfern/ui/core/view_models/favorites_viewmodel.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only rebuilds when this destination is added or removed.
    final active = ref.watch(
      favoritesViewModelProvider.select((ids) => ids.contains(id)),
    );
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => ref.read(favoritesViewModelProvider.notifier).toggle(id),
        child: Tooltip(
          message: active ? 'Remove from wishlist' : 'Add to wishlist',
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: HeartIcon(
              active: active,
              size: 21,
              inactiveColor: AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
