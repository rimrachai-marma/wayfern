import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Also lets a mouse drag lists. By default only touch and trackpads can, which
/// leaves horizontal rows stuck in a desktop browser.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
