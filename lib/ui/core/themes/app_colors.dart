import 'package:material_ui/material_ui.dart';

/// Colour tokens taken from the design reference.
///
/// Widgets should normally use `context.colors`, which follows the light or dark
/// theme. Use these directly only for things that look the same in both, such as
/// controls drawn on top of photos and the map.
abstract final class AppColors {
  static const primary = Color(0xFF013A36);
  static const primaryContainer = Color(0xFFD5E8E6);
  static const background = Color(0xFFF4F7FE);
  static const surface = Colors.white;
  static const text = Color(0xFF14181F);
  static const muted = Color(0xFF6E7580);
  static const border = Color(0xFFE1E5EE);
  static const star = Color(0xFFF5C21B);
  static const alert = Color(0xFFE5322D);

  static const darkPrimary = Color(0xFF7FD1C3);
  static const darkOnPrimary = Color(0xFF00201D);
  static const darkPrimaryContainer = Color(0xFF173B37);
  static const darkBackground = Color(0xFF0F1415);
  static const darkSurface = Color(0xFF1B2324);
  static const darkText = Color(0xFFE8ECEC);
  static const darkMuted = Color(0xFF9DA8A9);
  static const darkBorder = Color(0xFF2E393A);
}
