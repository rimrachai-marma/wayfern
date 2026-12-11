import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/view_models/favorites_viewmodel.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final active = context.select<FavoritesViewModel, bool>(
      (viewModel) => viewModel.isFavorite(id),
    );
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.read<FavoritesViewModel>().toggle(id),
        child: Tooltip(
          message: active ? 'Remove from wishlist' : 'Add to wishlist',
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(
              active ? Icons.favorite : Icons.favorite_border,
              size: 21,
              color: active ? AppColors.alert : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
