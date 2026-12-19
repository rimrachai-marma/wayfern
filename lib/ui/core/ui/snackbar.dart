import 'package:material_ui/material_ui.dart';

/// A short message that floats above the bottom bar, in the app's own colours.
void showMessage(BuildContext context, String text) {
  final colors = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        backgroundColor: colors.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.outlineVariant),
        ),
        content: Text(text, style: TextStyle(color: colors.onSurface)),
      ),
    );
}
