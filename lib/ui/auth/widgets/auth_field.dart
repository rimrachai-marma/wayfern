import 'package:material_ui/material_ui.dart';

class AuthField extends StatelessWidget {
  const AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    super.key,
    this.validator,
    this.keyboard,
    this.hidden = false,
    this.onToggleHidden,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;
  final bool hidden;

  /// Set for password fields to show the visibility button.
  final VoidCallback? onToggleHidden;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: hidden,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: onToggleHidden == null
              ? null
              : IconButton(
                  tooltip: hidden ? 'Show password' : 'Hide password',
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: onToggleHidden,
                ),
        ),
      ),
    );
  }
}
