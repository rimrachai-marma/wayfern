import 'package:material_ui/material_ui.dart';

/// The "you are here" dot, blue as in other map apps so it can't be taken for a
/// destination pin.
class MyLocationDot extends StatelessWidget {
  const MyLocationDot({super.key});

  static const _blue = Color(0xFF1A73E8);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'You are here',
      // A soft halo around a white-ringed dot.
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _blue.withValues(alpha: 0.22),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _blue,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x40000000), blurRadius: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
