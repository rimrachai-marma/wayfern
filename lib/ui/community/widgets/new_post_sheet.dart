import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/crop_screen.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// Writes a new post, or changes [editing].
Future<void> showPostSheet(BuildContext context, {Post? editing}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PostSheet(editing),
  );
}

class _PostSheet extends ConsumerStatefulWidget {
  const _PostSheet(this.editing);

  /// Null for a new post.
  final Post? editing;

  @override
  ConsumerState<_PostSheet> createState() => _PostSheetState();
}

class _PostSheetState extends ConsumerState<_PostSheet> {
  late final _text = TextEditingController(text: widget.editing?.text);

  /// The photos the post already has that are staying.
  late final _kept = [...?widget.editing?.photos];

  /// The photos being added.
  final _photos = <PickedPhoto>[];
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final room = Post.maxPhotos - _count;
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
        shape: _shape,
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

  int get _count => _kept.length + _photos.length;

  /// The shape all photos of the post share. Null while there are none, and
  /// for photos from before cropping.
  PhotoShape? get _shape =>
      _kept.isNotEmpty ? _kept.first.shape : _photos.firstOrNull?.shape;

  Widget _thumbnail(int index) {
    final height = 96 / (_shape?.aspectRatio ?? 4 / 3);
    final isKept = index < _kept.length;
    final bytes = isKept
        ? _kept[index].bytes
        : _photos[index - _kept.length].bytes;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: bytes != null
              ? Image.memory(
                  bytes,
                  width: 96,
                  height: height,
                  fit: BoxFit.cover,
                )
              : SizedBox(
                  width: 96,
                  height: height,
                  child: Photo(_kept[index].url!),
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
            onPressed: _sending
                ? null
                : () => setState(
                    () => isKept
                        ? _kept.removeAt(index)
                        : _photos.removeAt(index - _kept.length),
                  ),
          ),
        ),
      ],
    );
  }

  /// The sheet stays open if sending fails, so nothing typed is lost.
  Future<void> _post() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final viewModel = ref.read(communityViewModelProvider.notifier);
    final editing = widget.editing;
    final sent = editing == null
        ? await viewModel.create(_text.text, List.of(_photos))
        : await viewModel.edit(
            editing,
            text: _text.text,
            keptPhotos: List.of(_kept),
            newPhotos: List.of(_photos),
          );
    if (!mounted) return;
    if (sent) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _sending = false;
      _error = widget.editing == null
          ? 'Could not post. Check your internet and try again.'
          : 'Could not save. Check your internet and try again.';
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
          if (_count > 0)
            SizedBox(
              height: 96 / (_shape?.aspectRatio ?? 4 / 3),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _count,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) => _thumbnail(index),
              ),
            ),
          if (_count < Post.maxPhotos)
            Padding(
              padding: EdgeInsets.only(top: _count == 0 ? 0 : 8),
              child: OutlinedButton.icon(
                onPressed: _pickPhotos,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  _count == 0
                      ? 'Add photos'
                      : 'Add more ($_count/${Post.maxPhotos})',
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
            child: Text(
              widget.editing == null
                  ? (_sending ? 'Posting…' : 'Post')
                  : (_sending ? 'Saving…' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}
