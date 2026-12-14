import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

/// A chat bubble: yours on the right, other people's on the left.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.text,
    required this.date,
    required this.isMine,
    this.author,
    this.onDelete,
    this.attachment,
    this.delivered,
    this.seen = false,
    super.key,
  });

  MessageBubble.of(Message message, {this.onDelete, super.key})
    : text = message.text,
      date = message.date,
      isMine = message.isMine,
      author = message.author,
      attachment = null,
      delivered = null,
      seen = false;

  final String text;
  final DateTime date;
  final bool isMine;

  /// Shown above other people's messages. Null hides it.
  final String? author;

  /// Null when the message cannot be deleted.
  final VoidCallback? onDelete;

  /// Shows one tick (sent) or two (delivered) by the time. Null hides them.
  final bool? delivered;

  /// Adds "Seen" beside the ticks. Ignored when [delivered] is null.
  final bool seen;

  /// Something shown above the text, such as a photo.
  final Widget? attachment;

  @override
  Widget build(BuildContext context) {
    final color = isMine ? context.colors.onPrimary : context.colors.onSurface;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(date));
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Material(
            color: isMine
                ? context.colors.primary
                : context.colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onLongPress: onDelete,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isMine && author != null)
                      Text(
                        author!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: context.colors.primary,
                        ),
                      ),
                    ?attachment,
                    if (text.isNotEmpty) ...[
                      if (attachment != null) const SizedBox(height: 6),
                      Text(text, style: TextStyle(color: color)),
                    ],
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 11,
                            color: color.withValues(alpha: 0.7),
                          ),
                        ),
                        if (delivered != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            delivered! || seen ? Icons.done_all : Icons.done,
                            size: 14,
                            color: color.withValues(alpha: 0.8),
                            semanticLabel: delivered! ? 'Delivered' : 'Sent',
                          ),
                          if (seen) ...[
                            const SizedBox(width: 3),
                            Text(
                              'Seen',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
