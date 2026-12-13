import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/services/photo_crop_service.dart';
import 'package:wayfern/domain/models/post.dart';

/// Lets the user choose 1:1 or 4:5 for a post and place each photo inside it.
/// [shape] fixes the choice when the post already has photos. Returns null if
/// they back out.
Future<List<PickedPhoto>?> showCropScreen(
  BuildContext context,
  List<PickedPhoto> photos, {
  PhotoShape? shape,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<List<PickedPhoto>>(
      fullscreenDialog: true,
      builder: (_) => CropScreen(photos: photos, lockedShape: shape),
    ),
  );
}

class CropScreen extends StatefulWidget {
  const CropScreen({required this.photos, this.lockedShape, super.key});

  final List<PickedPhoto> photos;
  final PhotoShape? lockedShape;

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  late PhotoShape _shape = widget.lockedShape ?? PhotoShape.square;
  List<ui.Image>? _images;
  bool _failed = false;
  bool _saving = false;
  int _index = 0;

  /// How each photo was moved and zoomed. Missing means left in the middle.
  final _controllers = <int, TransformationController>{};

  /// The size of the frame on screen, the same for every photo.
  Size _frame = Size.zero;

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
  }

  Future<void> _decode() async {
    final images = <ui.Image>[];
    try {
      for (final photo in widget.photos) {
        final codec = await ui.instantiateImageCodec(photo.bytes);
        images.add((await codec.getNextFrame()).image);
        codec.dispose();
      }
    } on Exception catch (error) {
      debugPrint('Could not read a photo: $error');
      _disposeAll(images);
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return _disposeAll(images);
    setState(() => _images = images);
  }

  void _disposeAll(List<ui.Image> images) {
    for (final image in images) {
      image.dispose();
    }
  }

  void _resetMoves() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
  }

  @override
  void dispose() {
    _resetMoves();
    _disposeAll(_images ?? const []);
    super.dispose();
  }

  /// The photo's size when it just covers the frame.
  Size _coverSize(ui.Image image) {
    final actual = image.width / image.height;
    return actual > _shape.aspectRatio
        ? Size(_frame.height * actual, _frame.height)
        : Size(_frame.width, _frame.width / actual);
  }

  /// The part of the photo inside the frame, as fractions of the whole.
  Rect _areaOf(int index, ui.Image image) {
    final controller = _controllers[index];
    if (controller == null) {
      return centredCrop(
        Size(image.width.toDouble(), image.height.toDouble()),
        _shape,
      );
    }
    final size = _coverSize(image);
    final topLeft = controller.toScene(Offset.zero);
    final bottomRight = controller.toScene(Offset(_frame.width, _frame.height));
    return Rect.fromLTRB(
      (topLeft.dx / size.width).clamp(0, 1),
      (topLeft.dy / size.height).clamp(0, 1),
      (bottomRight.dx / size.width).clamp(0, 1),
      (bottomRight.dy / size.height).clamp(0, 1),
    );
  }

  Future<void> _done() async {
    final images = _images;
    if (images == null || _saving) return;
    setState(() => _saving = true);
    final cropped = [
      for (final (index, image) in images.indexed)
        await cropPhoto(image, _areaOf(index, image), _shape),
    ];
    if (mounted) Navigator.pop(context, cropped);
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.photos.length > 1
              ? 'Crop ${_index + 1} of ${widget.photos.length}'
              : 'Crop',
        ),
        actions: [
          TextButton(
            onPressed: images == null || _saving ? null : _done,
            child: Text(_saving ? 'Saving…' : 'Done'),
          ),
        ],
      ),
      body: SafeArea(
        child: _failed
            ? const Center(child: Text('Could not open that photo.'))
            : images == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(child: Center(child: _cropArea(images[_index]))),
                  const SizedBox(height: 12),
                  if (widget.lockedShape == null)
                    SegmentedButton<PhotoShape>(
                      segments: [
                        for (final shape in PhotoShape.values)
                          ButtonSegment(value: shape, label: Text(shape.label)),
                      ],
                      selected: {_shape},
                      onSelectionChanged: (chosen) => setState(() {
                        _resetMoves();
                        _shape = chosen.first;
                      }),
                    )
                  else
                    Text('Same shape as the others: ${_shape.label}'),
                  const SizedBox(height: 8),
                  const Text('Drag to move, pinch or scroll to zoom'),
                  if (images.length > 1) _thumbnails(),
                  const SizedBox(height: 12),
                ],
              ),
      ),
    );
  }

  Widget _cropArea(ui.Image image) => AspectRatio(
    aspectRatio: _shape.aspectRatio,
    child: LayoutBuilder(
      builder: (context, constraints) {
        _frame = constraints.biggest;
        final size = _coverSize(image);
        final controller = _controllers.putIfAbsent(
          _index,
          // Starts in the middle.
          () => TransformationController(
            Matrix4.translationValues(
              (_frame.width - size.width) / 2,
              (_frame.height - size.height) / 2,
              0,
            ),
          ),
        );
        return ClipRect(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: InteractiveViewer(
              key: ValueKey((_index, _shape)),
              transformationController: controller,
              constrained: false,
              maxScale: 4,
              child: SizedBox.fromSize(
                size: size,
                child: RawImage(image: image, fit: BoxFit.fill),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _thumbnails() => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => GestureDetector(
          onTap: () => setState(() => _index = index),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: index == _index
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
            ),
            child: Image.memory(
              widget.photos[index].bytes,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              semanticLabel: 'Photo ${index + 1}',
            ),
          ),
        ),
      ),
    ),
  );
}
