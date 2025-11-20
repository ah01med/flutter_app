// Register screen for BelajarHub (affordability, trust, coordination)

import 'package:flutter/material.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:belajarhub/widgets/input_field.dart';
import 'package:belajarhub/widgets/app_button.dart';
import 'package:belajarhub/services/auth_service.dart';
import 'package:belajarhub/services/notification_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.learner;
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await AuthService().registerWithEmail(
        email: _email.text.trim(),
        password: _password.text.trim(),
        displayName: _name.text.trim(),
        role: _role,
      );
      if (profile != null) {
        await NotificationService().saveToken(profile.uid);
        if (!mounted) return;
        switch (profile.role) {
          case UserRole.admin:
            Navigator.pushReplacementNamed(context, routeAdmin);
            break;
          case UserRole.tutor:
            Navigator.pushReplacementNamed(context, routeTutor);
            break;
          case UserRole.learner:
            Navigator.pushReplacementNamed(context, routeLearner);
            break;
        }
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStart, gradientMiddle, gradientEnd],
          ),
        ),
        padding: kScreenPadding,
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandHeader(),
                  const SizedBox(height: 24),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: colorLightRed),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Role',
                            style: TextStyle(
                              color: textLight,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _RoleToggleButton(
                                label: 'Learner',
                                selected: _role == UserRole.learner,
                                onTap: () =>
                                    setState(() => _role = UserRole.learner),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _RoleToggleButton(
                                label: 'Tutor',
                                selected: _role == UserRole.tutor,
                                onTap: () =>
                                    setState(() => _role = UserRole.tutor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        InputField(
                          controller: _name,
                          label: 'Full Name',
                          hint: 'Your name',
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter your name'
                              : null,
                          prefix: const Icon(Icons.person_outline,
                              color: textLight),
                        ),
                        const SizedBox(height: 12),
                        InputField(
                          controller: _email,
                          label: 'Email',
                          hint: 'you@example.com',
                          type: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? AppStrings.errInvalidEmail
                              : null,
                          prefix: const Icon(Icons.email_outlined,
                              color: textLight),
                        ),
                        const SizedBox(height: 12),
                        InputField(
                          controller: _password,
                          label: 'Password',
                          obscure: _obscure,
                          validator: (v) => (v == null || v.length < 6)
                              ? AppStrings.errWeakPassword
                              : null,
                          prefix:
                              const Icon(Icons.lock_outline, color: textLight),
                          suffix: IconButton(
                            icon: Icon(
                                _obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.white70),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                            label: 'CREATE ACCOUNT',
                            loading: _loading,
                            onPressed: _register),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, routeLogin),
                          style: TextButton.styleFrom(
                              foregroundColor:
                                  const Color.fromARGB(255, 245, 250, 253)),
                          child: const Text('Already have an account? Login'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleToggleButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? colorMainSkyBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'Image/ICON.png',
          height: 120,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.menu_book_rounded,
            size: 96,
            color: textLight,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
              letterSpacing: 1.2,
            ),
            children: [
              TextSpan(
                text: 'BELAJAR',
                style: TextStyle(color: Colors.white),
              ),
              TextSpan(
                text: 'HUB',
                style: TextStyle(color: Color(0xFFF6C343)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
