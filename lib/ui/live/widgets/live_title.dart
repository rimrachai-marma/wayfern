import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

/// An app bar title with a small line about who is there underneath.
class LiveTitle extends StatelessWidget {
  const LiveTitle(this.title, {this.status, super.key});

  final String title;

  /// Null hides the second line.
  final String? status;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (status != null)
          Text(
            status!,
            style: TextStyle(
              fontSize: 12,
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// "Priya is typing…", above the message box of a chat room.
class TypingLine extends StatelessWidget {
  const TypingLine(this.names, {super.key});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final who = switch (names) {
      [final one] => '$one is',
      [final one, final two] => '$one and $two are',
      _ => 'Several people are',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '$who typing…',
          style: TextStyle(
            fontSize: 12,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
