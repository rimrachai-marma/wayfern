import 'package:material_ui/material_ui.dart';

/// Shown where nearby places would be, while there is no location.
class SetLocationPrompt extends StatelessWidget {
  const SetLocationPrompt({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Set your location to see places near you.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: const Icon(Icons.location_on_outlined),
          label: const Text('Set location'),
        ),
      ],
    ),
  );
}
