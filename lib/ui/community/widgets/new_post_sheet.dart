import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/crop_screen.dart';

Future<void> showNewPostSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _NewPostSheet(),
  );
}

class _NewPostSheet extends ConsumerStatefulWidget {
  const _NewPostSheet();

  @override
  ConsumerState<_NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends ConsumerState<_NewPostSheet> {
  final _text = TextEditingController();
  final _photos = <PickedPhoto>[];
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final room = Post.maxPhotos - _photos.length;
    if (room <= 0) return;
    try {
      final picked = await ref
          .read(communityViewModelProvider.notifier)
          .pickPhotos(limit: room);
      if (picked.isEmpty || !mounted) return;
      // Later photos keep the shape of the ones already added.
      final cropped = await showCropScreen(
        context,
        picked.take(room).toList(),
        shape: _photos.isEmpty ? null : _photos.first.shape,
      );
      if (cropped == null || !mounted) return;
      setState(() {
        _photos.addAll(cropped);
        _error = null;
      });
    } on Exception {
      if (mounted) setState(() => _error = 'Could not open that photo.');
    }
  }

  /// The sheet stays open if sending fails, so nothing typed is lost.
  Future<void> _post() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final sent = await ref
        .read(communityViewModelProvider.notifier)
        .create(_text.text, List.of(_photos));
    if (!mounted) return;
    if (sent) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _sending = false;
      _error = 'Could not post. Check your internet and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the view model alive while the sheet is open.
    ref.watch(communityViewModelProvider);
    final error = _error;
    return SingleChildScrollView(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Share a travel moment',
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_photos.isNotEmpty)
            SizedBox(
              height: 96 / _photos.first.shape!.aspectRatio,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _photos[index].bytes,
                        width: 96,
                        height: 96 / _photos.first.shape!.aspectRatio,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton.filledTonal(
                        tooltip: 'Remove photo ${index + 1}',
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _photos.removeAt(index)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_photos.length < Post.maxPhotos)
            Padding(
              padding: EdgeInsets.only(top: _photos.isEmpty ? 0 : 8),
              child: OutlinedButton.icon(
                onPressed: _pickPhotos,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  _photos.isEmpty
                      ? 'Add photos'
                      : 'Add more (${_photos.length}/${Post.maxPhotos})',
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: _text.text.trim().isEmpty || _sending ? null : _post,
            child: Text(_sending ? 'Posting…' : 'Post'),
          ),
        ],
      ),
    );
  }
}
