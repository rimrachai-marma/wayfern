import 'package:material_ui/material_ui.dart';

extension ThemeContext on BuildContext {
  /// The colors of the current theme, light or dark.
  ColorScheme get colors => Theme.of(this).colorScheme;
}
