import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'hostel_list_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
  }

  Future<void> _submit() async {
    final name = _nameC.text.trim();
    final email = _emailC.text.trim();
    final pass = _passC.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      _msg('Please fill in all fields.');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      _msg('Please enter a valid email address.');
      return;
    }
    if (pass.length < 6) {
      _msg('Password must be at least 6 characters.');
      return;
    }
    if (pass != _confirmC.text) {
      _msg('Passwords do not match.');
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService.instance.signUp(
        name: name,
        email: email,
        password: pass,
      );
      await AuthService.instance.signOut();
      if (!mounted) return;
      _msg('Account created. Please log in.');
      Navigator.of(context).pop(email);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _msg(e.toString());
    }
  }

  Future<void> _handleGoogle() async {
    setState(() => _googleLoading = true);
    try {
      final signedIn = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (signedIn) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HostelListScreen()),
          (route) => false,
        );
      } else {
        setState(() => _googleLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _googleLoading = false);
      _msg(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final toggle = PasswordToggle(
      obscured: _obscure,
      onTap: () => setState(() => _obscure = !_obscure),
    );

    return AuthScaffold(
      title: 'Create Account',
      subtitle: 'Join BoardersBook to review hostels and save your favorites.',
      actionLabel: 'Sign In',
      onAction: () => Navigator.of(context).maybePop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(
            controller: _nameC,
            hint: 'Full name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          AuthField(
            controller: _emailC,
            hint: 'Email',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          AuthField(
            controller: _passC,
            hint: 'Password (6+ characters)',
            icon: Icons.lock_outline,
            obscure: _obscure,
            suffix: toggle,
          ),
          const SizedBox(height: 14),
          AuthField(
            controller: _confirmC,
            hint: 'Confirm password',
            icon: Icons.lock_outline,
            obscure: _obscure,
          ),
          const SizedBox(height: 22),
          AuthButton(label: 'Sign Up', loading: _loading, onPressed: _submit),
          const SizedBox(height: 22),
          const AuthDivider(text: 'or sign up with'),
          const SizedBox(height: 18),
          GoogleButton(onPressed: _handleGoogle, loading: _googleLoading),
        ],
      ),
    );
  }
}
