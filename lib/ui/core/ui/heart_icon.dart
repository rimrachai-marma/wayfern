import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';

/// A heart that pops when it becomes filled, so a like feels answered. With
/// "remove animations" on in the phone's settings it just changes.
class HeartIcon extends StatefulWidget {
  const HeartIcon({
    required this.active,
    this.size,
    this.inactiveColor,
    super.key,
  });

  final bool active;
  final double? size;

  /// Null uses the theme's icon colour.
  final Color? inactiveColor;

  @override
  State<HeartIcon> createState() => _HeartIconState();
}

class _HeartIconState extends State<HeartIcon>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// Swells quickly, then settles back with a small bounce.
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.4,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.4,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 70,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(HeartIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        !oldWidget.active &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(
        widget.active ? Icons.favorite : Icons.favorite_border,
        size: widget.size,
        color: widget.active ? AppColors.alert : widget.inactiveColor,
      ),
    );
  }
}
