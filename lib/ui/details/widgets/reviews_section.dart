import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/use_cases/sort_reviews.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/review_card.dart';
import 'package:wayfern/ui/details/widgets/review_sheet.dart';

/// Your own review and the latest few from others. The rest are one tap away
/// on their own screen, so a place with many reviews keeps a short page.
class ReviewsSection extends ConsumerWidget {
  const ReviewsSection(this.destinationId, {super.key});

  /// How many reviews from others the details page shows.
  static const previewCount = 3;

  final String destinationId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    // Taken before waiting, in case this section scrolls away meanwhile.
    final container = ProviderScope.containerOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final provider = reviewsViewModelProvider(destinationId);
    final subscription = container.listen(provider, (_, _) {});
    final deleted = await container.read(provider.notifier).delete();
    subscription.close();
    if (!deleted && context.mounted) {
      showMessage(context, 'Could not delete. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reviewsViewModelProvider(destinationId));
    final mine = state.mine;
    final newestFirst = sortReviews(state.others, ReviewSort.newest);
    final shown =
        (mine == null ? 0 : 1) + newestFirst.take(previewCount).length;
    final total = (mine == null ? 0 : 1) + state.others.length;
    void write() => unawaited(showReviewSheet(context, destinationId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mine == null && !state.canPost)
          Text(
            'Log in to write a review.',
            style: TextStyle(color: context.colors.onSurfaceVariant),
          )
        else if (mine == null)
          OutlinedButton.icon(
            onPressed: write,
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Write a review'),
          )
        else
          ReviewCard(
            mine,
            isMine: true,
            actions: [
              IconButton(
                tooltip: 'Edit your review',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: write,
              ),
              IconButton(
                tooltip: 'Delete your review',
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
        for (final review in newestFirst.take(previewCount)) ReviewCard(review),
        if (total > shown)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.push(Routes.reviews(destinationId)),
              child: Text('See all $total reviews'),
            ),
          ),
      ],
    );
  }
}
