import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/empty_state.dart';
import 'package:wayfern/ui/wishlist/view_models/wishlist_viewmodel.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({required this.viewModel, super.key});

  final WishlistViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final saved = viewModel.saved;
          if (saved.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'Nothing saved yet',
              message: 'Tap the heart on any destination to save it.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: saved.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => DestinationTile(saved[i]),
          );
        },
      ),
    );
  }
}
