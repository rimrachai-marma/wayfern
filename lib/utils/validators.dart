final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateRequired(String? value) =>
    (value?.trim().isEmpty ?? true) ? 'This field is required' : null;

String? validateEmail(String? value) =>
    _emailPattern.hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email address';

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.length < 8) return 'Use at least 8 characters';
  if (!password.contains(RegExp('[A-Za-z]')) ||
      !password.contains(RegExp(r'\d'))) {
    return 'Include a letter and a number';
  }
  return null;
}
