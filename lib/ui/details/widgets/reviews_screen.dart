import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/sort_reviews.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';
import 'package:wayfern/ui/details/widgets/review_card.dart';

/// Every review of one place, in a list that builds only what is on screen.
class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({required this.destination, super.key});

  final Destination destination;

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  static const _labels = {
    ReviewSort.newest: 'Newest',
    ReviewSort.highest: 'Highest',
    ReviewSort.lowest: 'Lowest',
  };

  ReviewSort _sort = ReviewSort.newest;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewsViewModelProvider(widget.destination.id));
    final mine = state.mine;
    final reviews = sortReviews([?mine, ...state.others], _sort);
    return Scaffold(
      appBar: AppBar(title: Text('Reviews · ${widget.destination.name}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${reviews.length} '
                  '${reviews.length == 1 ? 'review' : 'reviews'}',
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                // A Wrap, so on a narrow screen the chips go to the next line.
                Wrap(
                  spacing: 8,
                  children: [
                    for (final MapEntry(:key, :value) in _labels.entries)
                      ChoiceChip(
                        label: Text(value),
                        selected: _sort == key,
                        onSelected: (_) => setState(() => _sort = key),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: reviews.isEmpty
                ? Center(
                    child: Text(
                      'No reviews yet.',
                      style: TextStyle(color: context.colors.onSurfaceVariant),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: reviews.length,
                    itemBuilder: (context, index) => ReviewCard(
                      reviews[index],
                      isMine: reviews[index] == mine,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
