import 'package:material_ui/material_ui.dart';

/// Fades its child in, rising a few pixels, when it first appears. In a list
/// that means each item eases in as it scrolls into view. With "remove
/// animations" on in the phone's settings it simply shows.
class FadeIn extends StatefulWidget {
  const FadeIn({required this.child, super.key});

  final Widget child;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final _rise = Tween(
    begin: const Offset(0, 0.05),
    end: Offset.zero,
  ).animate(_curve);
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The setting can only be read once there is a context.
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _rise, child: widget.child),
    );
  }
}
