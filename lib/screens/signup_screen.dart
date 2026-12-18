import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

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

  bool _loading = false;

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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.beige),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Create account',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.beige,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Join BoardersBook to review hostels.',
                      style: TextStyle(fontSize: 15, color: AppColors.sky),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 240,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.beige,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label('Full name'),
                    AppTextField(
                      controller: _nameC,
                      hintText: 'Your name',
                      prefixIcon: LucideIcons.user,
                    ),
                    const SizedBox(height: 16),
                    _label('Email'),
                    AppTextField(
                      controller: _emailC,
                      hintText: 'you@example.com',
                      prefixIcon: LucideIcons.mail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _label('Password'),
                    AppTextField(
                      controller: _passC,
                      hintText: 'At least 6 characters',
                      prefixIcon: LucideIcons.lock,
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    _label('Confirm password'),
                    AppTextField(
                      controller: _confirmC,
                      hintText: 'Repeat your password',
                      prefixIcon: LucideIcons.lock,
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),

                    PrimaryButton(
                      label: _loading ? 'Please wait...' : 'Sign up',
                      onPressed: _loading ? null : _submit,
                    ),

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
