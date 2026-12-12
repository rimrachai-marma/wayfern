import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';

/// The photo inside a private message. Tap it to see it full screen.
class MessagePhoto extends ConsumerWidget {
  const MessagePhoto(this.message, {super.key});

  final DirectMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = _image(ref);
    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  child: Center(child: _image(ref, fit: BoxFit.contain)),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    tooltip: 'Close',
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 240, height: 240, child: image),
      ),
    );
  }

  Widget _image(WidgetRef ref, {BoxFit fit = BoxFit.cover}) {
    final bytes = message.imageBytes;
    if (bytes != null) return Image.memory(bytes, fit: fit);
    final url = ref.watch(messagePhotoUrlProvider(message.imagePath!));
    return switch (url) {
      AsyncValue(value: final address?) => Image.network(
        address,
        fit: fit,
        errorBuilder: (_, _, _) => const _PhotoPlaceholder(failed: true),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : const _PhotoPlaceholder(),
      ),
      AsyncError() => const _PhotoPlaceholder(failed: true),
      _ => const _PhotoPlaceholder(),
    };
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.failed = false});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black12,
      child: Center(
        child: failed
            ? const Icon(Icons.broken_image_outlined)
            : const CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
