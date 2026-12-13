import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/ui/photo.dart';

/// One photo in a [PhotoCarousel]: a web address, or bytes held in memory
/// (a photo not uploaded yet, or in demo mode).
class CarouselPhoto {
  const CarouselPhoto({this.url, this.bytes, this.credit})
    : assert(url != null || bytes != null, 'needs a url or bytes');

  final String? url;
  final Uint8List? bytes;

  /// Who took it and the licence, shown over the photo when known.
  final String? credit;

  Widget build() =>
      bytes != null ? Image.memory(bytes!, fit: BoxFit.cover) : Photo(url!);
}

/// A row of photos you swipe through, with a counter and dots, like a post on
/// Instagram. Tapping a photo opens it full screen. With one photo it is just
/// that photo, with no counter.
class PhotoCarousel extends StatefulWidget {
  const PhotoCarousel({
    required this.photos,
    this.onPageChanged,
    this.showCredit = true,
    super.key,
  });

  final List<CarouselPhoto> photos;
  final ValueChanged<int>? onPageChanged;
  final bool showCredit;

  @override
  State<PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<PhotoCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.isEmpty) return const SizedBox.shrink();
    final credit = photos[_page].credit;
    return Stack(
      fit: StackFit.expand,
      children: [
        ScrollConfiguration(
          // A mouse can drag the photos too, not only a finger.
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          child: PageView.builder(
            controller: _controller,
            itemCount: photos.length,
            onPageChanged: (page) {
              setState(() => _page = page);
              widget.onPageChanged?.call(page);
            },
            itemBuilder: (context, index) => GestureDetector(
              onTap: () => showPhotoViewer(context, photos, index),
              child: photos[index].build(),
            ),
          ),
        ),
        if (photos.length > 1) ...[
          // Bottom right: the top corners hold buttons on the destination page.
          Positioned(
            bottom: 8,
            right: 10,
            child: IgnorePointer(child: _Pill('${_page + 1}/${photos.length}')),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (widget.showCredit && credit != null && credit.isNotEmpty)
          Positioned(
            left: 8,
            bottom: photos.length > 1 ? 24 : 8,
            right: 60,
            child: IgnorePointer(child: _Credit(credit)),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    ),
  );
}

class _Credit extends StatelessWidget {
  const _Credit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    'Photo: $text',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 10,
      shadows: [Shadow(blurRadius: 4)],
    ),
  );
}

/// Opens the photos full screen, starting at [initial]. Pinch to zoom, swipe
/// to move between photos.
Future<void> showPhotoViewer(
  BuildContext context,
  List<CarouselPhoto> photos,
  int initial,
) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _PhotoViewer(photos, initial),
    ),
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer(this.photos, this.initial);

  final List<CarouselPhoto> photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initial,
  );
  late int _page = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final credit = photos[_page].credit;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: photos.length > 1
            ? Text('${_page + 1} of ${photos.length}')
            : null,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: PageView.builder(
              controller: _controller,
              itemCount: photos.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: photos[index].bytes != null
                      ? Image.memory(photos[index].bytes!, fit: BoxFit.contain)
                      : Image.network(
                          photos[index].url!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                            size: 48,
                          ),
                        ),
                ),
              ),
            ),
          ),
          if (credit != null && credit.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(child: _Credit(credit)),
            ),
        ],
      ),
    );
  }
}
