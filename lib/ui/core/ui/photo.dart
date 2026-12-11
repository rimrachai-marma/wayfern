import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Network photo with a plain placeholder while loading or when it cannot be
/// loaded. On phones, a photo seen once is kept for offline use.
class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, this.width, this.height});

  final String url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: const Color(0xFFCFE0DF),
      child: const Icon(Icons.landscape_outlined, color: Colors.white),
    );
    // A web browser keeps its own cache.
    final ImageProvider image = kIsWeb
        ? NetworkImage(url)
        : CachedNetworkImageProvider(url);
    return Image(
      image: image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}
