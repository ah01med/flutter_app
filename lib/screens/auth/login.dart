// Login screen for BelajarHub (affordability, trust, coordination)

import 'package:flutter/material.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:belajarhub/utils/theme.dart';
import 'package:belajarhub/widgets/input_field.dart';
import 'package:belajarhub/widgets/app_button.dart';
import 'package:belajarhub/services/auth_service.dart';
import 'package:belajarhub/services/notification_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await AuthService().signInWithEmail(
        _email.text.trim(),
        _password.text.trim(),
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
                      children: [
                        InputField(
                          controller: _email,
                          label: 'Email',
                          hint: 'you@example.com',
                          type: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? AppStrings.errInvalidEmail
                              : null,
                          prefix: const Icon(
                            Icons.email_outlined,
                            color: textLight,
                          ),
                          fieldKey: const Key('emailField'),
                        ),
                        const SizedBox(height: 12),
                        InputField(
                          controller: _password,
                          label: 'Password',
                          obscure: _obscure,
                          validator: (v) => (v == null || v.length < 6)
                              ? AppStrings.errWeakPassword
                              : null,
                          prefix: const Icon(
                            Icons.lock_outline,
                            color: textLight,
                          ),
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white70,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          fieldKey: const Key('passwordField'),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'LOGIN',
                          loading: _loading,
                          onPressed: _login,
                          buttonKey: const Key('loginButton'),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            routeRegister,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Don\'t have an account? Register'),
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

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('Image/ICON.png', height: 150),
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
