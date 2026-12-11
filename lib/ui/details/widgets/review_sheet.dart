import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';

/// Writes a new review, or edits the existing one.
Future<void> showReviewSheet(BuildContext context, String destinationId) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReviewSheet(destinationId),
  );
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet(this.destinationId);

  final String destinationId;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _saving = false;
  bool _failed = false;

  /// The sheet stays open if saving fails, so the text is not lost.
  Future<void> _post() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await ref
        .read(reviewsViewModelProvider(widget.destinationId).notifier)
        .save(rating: _rating, comment: _comment.text);
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  void initState() {
    super.initState();
    final mine = ref.read(reviewsViewModelProvider(widget.destinationId)).mine;
    _rating = mine?.rating ?? 0;
    _comment.text = mine?.comment ?? '';
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = reviewsViewModelProvider(widget.destinationId);
    // Keeps the view model alive while the sheet is open.
    ref.watch(provider);
    final complete = _rating > 0 && _comment.text.trim().isNotEmpty;
    return Padding(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: i == 1 ? '1 star' : '$i stars',
                  iconSize: 36,
                  color: AppColors.star,
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                  ),
                  onPressed: () => setState(() => _rating = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _comment,
            minLines: 3,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'How was your visit?'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Could not post. Check your internet and try again.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: complete && !_saving ? _post : null,
            child: const Text('Post review'),
          ),
        ],
      ),
    );
  }
}
