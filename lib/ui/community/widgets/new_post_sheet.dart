import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';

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
  /// The storage bucket refuses anything bigger.
  static const _maxPhotoBytes = 5 * 1024 * 1024;

  final _text = TextEditingController();
  PickedPhoto? _photo;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await ref
          .read(communityViewModelProvider.notifier)
          .pickPhoto();
      if (photo == null || !mounted) return;
      final tooBig = photo.bytes.length > _maxPhotoBytes;
      setState(() {
        if (!tooBig) _photo = photo;
        _error = tooBig ? 'That photo is over 5 MB. Choose another.' : null;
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
        .create(_text.text, _photo);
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
    final photo = _photo;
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
          if (photo != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(photo.bytes, height: 180, fit: BoxFit.cover),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _photo = null),
              icon: const Icon(Icons.close),
              label: const Text('Remove photo'),
            ),
          ] else
            OutlinedButton.icon(
              onPressed: _pickPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add a photo'),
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
