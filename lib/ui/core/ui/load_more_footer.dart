import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// The end of a list that has more to show. A list only builds what is near the
/// screen, so this is built as the user scrolls close to the end, and then asks
/// for the next page by itself. If that fails it shows a button to try again,
/// instead of asking over and over.
class LoadMoreFooter extends StatefulWidget {
  const LoadMoreFooter({
    required this.onLoadMore,
    this.loading = false,
    super.key,
  });

  /// Loads the next page. Returns false when it could not.
  final Future<bool> Function() onLoadMore;

  /// True while a page is on its way.
  final bool loading;

  @override
  State<LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<LoadMoreFooter> {
  var _failed = false;

  @override
  void initState() {
    super.initState();
    // After this frame, because loading changes what the list shows.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _failed = false);
    final loaded = await widget.onLoadMore();
    if (mounted && !loaded) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _failed && !widget.loading
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load more.'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => unawaited(_load()),
                    child: const Text('Try again'),
                  ),
                ],
              )
            : const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
      ),
    );
  }
}
