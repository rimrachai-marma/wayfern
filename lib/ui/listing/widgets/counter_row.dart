import 'package:material_ui/material_ui.dart';

/// A label with minus and plus buttons.
class CounterRow extends StatelessWidget {
  const CounterRow({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 1,
    this.hint,
    super.key,
  });

  final String label;
  final int value;
  final int max;

  /// The smallest value the buttons allow.
  final int min;

  /// A line of help under the label.
  final String? hint;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: hint == null ? null : Text(hint!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.outlined(
            tooltip: 'Fewer $label',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(width: 36, child: Center(child: Text('$value'))),
          IconButton.outlined(
            tooltip: 'More $label',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
