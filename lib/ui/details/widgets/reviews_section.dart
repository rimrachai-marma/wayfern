import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/review_sheet.dart';

class ReviewsSection extends ConsumerWidget {
  const ReviewsSection(this.destinationId, {super.key});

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
          _ReviewCard(
            mine,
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
        for (final review in state.others) _ReviewCard(review),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review, {this.actions = const []});

  final Review review;

  /// Only the user's own review has these.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  actions.isEmpty ? review.author : '${review.author} (you)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              ...actions,
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Semantics(
                label: '${review.rating} out of 5 stars',
                child: Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        i <= review.rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 18,
                        color: AppColors.star,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                MaterialLocalizations.of(context).formatShortDate(review.date),
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment),
        ],
      ),
    );
  }
}
