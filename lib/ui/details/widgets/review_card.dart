import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

/// One review. A long comment is cut after [collapsedLines] lines, with a
/// button to read the rest, so a few wordy reviews do not fill the page.
class ReviewCard extends StatelessWidget {
  const ReviewCard(
    this.review, {
    this.isMine = false,
    this.actions = const [],
    super.key,
  });

  static const collapsedLines = 3;

  final Review review;

  /// The user's own review is marked "(you)".
  final bool isMine;

  /// Edit and delete buttons, for the user's own review on the details page.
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
                  isMine ? '${review.author} (you)' : review.author,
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
              Flexible(
                child: Text(
                  MaterialLocalizations.of(context)
                      .formatShortDate(review.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Comment(review.comment),
        ],
      ),
    );
  }
}

class _Comment extends StatefulWidget {
  const _Comment(this.text);

  final String text;

  @override
  State<_Comment> createState() => _CommentState();
}

class _CommentState extends State<_Comment> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: ReviewCard.collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final tooLong = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              maxLines: tooLong && !_expanded
                  ? ReviewCard.collapsedLines
                  : null,
              overflow: tooLong && !_expanded ? TextOverflow.ellipsis : null,
            ),
            if (tooLong)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(_expanded ? 'Show less' : 'Read more'),
                ),
              ),
          ],
        );
      },
    );
  }
}
