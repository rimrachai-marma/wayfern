import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/auth/view_models/auth_viewmodel.dart';
import 'package:wayfern/ui/auth/widgets/auth_field.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/utils/error_messages.dart';
import 'package:wayfern/utils/result.dart';
import 'package:wayfern/utils/validators.dart';

/// Login and registration in one screen.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  AuthViewModel get _viewModel => ref.read(authViewModelProvider.notifier);
  AuthFormState get _state => ref.read(authViewModelProvider);

  @override
  void dispose() {
    for (final c in [_name, _username, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_state.isRegistering) {
      await _register();
    } else {
      await _signIn();
    }
  }

  Future<void> _signIn() async {
    final result = await _viewModel.signIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (result case Failure(:final error)) {
      showMessage(context, friendlyError(error));
    }
  }

  Future<void> _google() async {
    final result = await _viewModel.signInWithGoogle();
    if (!mounted) return;
    if (result case Failure(:final error)) {
      showMessage(
        context,
        'Could not start Google sign-in. ${friendlyError(error)}',
      );
    }
  }

  Future<void> _register() async {
    if (!_state.termsAccepted) {
      showMessage(context, 'Please accept the terms and conditions');
      return;
    }
    final result = await _viewModel.signUp((
      name: _name.text.trim(),
      username: _username.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      password: _password.text,
    ));
    if (!mounted) return;
    switch (result) {
      case Failure(:final error):
        showMessage(context, friendlyError(error));
      case Ok(value: true):
        showMessage(context, 'Check your email to confirm your account');
        _viewModel.showSignIn();
      case Ok():
    }
  }

  Future<void> _forgotPassword() async {
    if (validateEmail(_email.text) != null) {
      showMessage(context, 'Type your email above first');
      return;
    }
    final result = await _viewModel.resetPassword(_email.text.trim());
    if (!mounted) return;
    showMessage(context, switch (result) {
      Failure(:final error) => friendlyError(error),
      Ok() => 'Password reset email sent',
    });
  }

  void _toggleMode() {
    _form.currentState?.reset();
    _viewModel.toggleMode();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the form when its state changes.
    ref.watch(authViewModelProvider);
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                ..._header(),
                const SizedBox(height: 24),
                ..._fields(),
                const SizedBox(height: 8),
                ..._actions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _header() {
    final registering = _state.isRegistering;
    return [
      Text(
        registering ? 'Create account' : 'Welcome back',
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Text(
        registering
            ? 'Join Wayfern and start planning.'
            : 'Log in to continue your journey.',
        style: TextStyle(color: context.colors.onSurfaceVariant),
      ),
      if (_viewModel.isDemo) ...[
        const SizedBox(height: 8),
        Text(
          'Demo mode: any valid email works. Nothing is sent online.',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    ];
  }

  List<Widget> _fields() {
    final registering = _state.isRegistering;
    return [
      if (registering) ...[
        AuthField(
          controller: _name,
          hint: 'Full name',
          icon: Icons.person_outline,
          validator: validateRequired,
        ),
        AuthField(
          controller: _username,
          hint: 'Username',
          icon: Icons.alternate_email,
          validator: validateRequired,
        ),
      ],
      AuthField(
        controller: _email,
        hint: 'Email address',
        icon: Icons.mail_outline,
        keyboard: TextInputType.emailAddress,
        validator: validateEmail,
      ),
      if (registering)
        AuthField(
          controller: _phone,
          hint: 'Phone number (optional)',
          icon: Icons.phone_outlined,
          keyboard: TextInputType.phone,
        ),
      AuthField(
        controller: _password,
        hint: 'Password',
        icon: Icons.lock_outline,
        hidden: _state.passwordHidden,
        onToggleHidden: _viewModel.togglePasswordVisibility,
        validator: registering ? validatePassword : validateRequired,
      ),
      if (registering) ...[
        AuthField(
          controller: _confirm,
          hint: 'Confirm password',
          icon: Icons.lock_outline,
          hidden: _state.passwordHidden,
          onToggleHidden: _viewModel.togglePasswordVisibility,
          validator: (value) =>
              value == _password.text ? null : 'Passwords do not match',
        ),
        CheckboxListTile(
          value: _state.termsAccepted,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('I accept the terms and conditions'),
          onChanged: (value) =>
              _viewModel.acceptTerms(accepted: value ?? false),
        ),
      ] else
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _forgotPassword,
            child: const Text('Forgot password?'),
          ),
        ),
    ];
  }

  List<Widget> _actions() {
    final registering = _state.isRegistering;
    final busy = _state.isBusy;
    final submitLabel = registering ? 'Register' : 'Log in';
    return [
      FilledButton(
        onPressed: busy ? null : _submit,
        child: Text(busy ? 'Please wait…' : submitLabel),
      ),
      // Needs a real backend to remember who signed in.
      if (!_viewModel.isDemo) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _google,
          icon: const Icon(Icons.g_mobiledata, size: 28),
          label: const Text('Continue with Google'),
        ),
      ],
      const SizedBox(height: 8),
      TextButton(
        onPressed: _toggleMode,
        child: Text(
          registering
              ? 'I already have an account'
              : 'New here? Create an account',
        ),
      ),
      TextButton(
        onPressed: _viewModel.continueAsGuest,
        child: const Text('Continue as guest'),
      ),
    ];
  }
}
