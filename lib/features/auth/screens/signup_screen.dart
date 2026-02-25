import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool isLoading = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _formError;

  // ---------------- SIGNUP FUNCTION ----------------
  void _signup() async {
    debugPrint('Signup button pressed'); // LOG
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final lp = context.read<LanguageProvider>();

    debugPrint('Start validation: n=$name, e=$email');

    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _formError = null;
    });

    if (name.isEmpty) {
      setState(() => _nameError = lp.translate('name_required'));
      return;
    }
    if (name.length < 3) {
      setState(() => _nameError = lp.translate('name_min'));
      return;
    }
    if (name.contains('@') ||
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(name)) {
      setState(() => _nameError = lp.translate('name_not_email'));
      return;
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(name)) {
      setState(() => _nameError = lp.translate('name_letters'));
      return;
    }

    if (email.isEmpty) {
      setState(() => _emailError = lp.translate('please_enter_email'));
      return;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _emailError = lp.translate('email_invalid'));
      return;
    }

    if (password.isEmpty) {
      setState(() => _passwordError = lp.translate('password_required'));
      return;
    }
    if (password.length < 6) {
      setState(() => _passwordError = lp.translate('password_min'));
      return;
    }

    if (confirmPassword.isEmpty) {
      setState(() => _confirmPasswordError = lp.translate('confirm_password_required'));
      return;
    }
    if (password != confirmPassword) {
      setState(() => _confirmPasswordError = lp.translate('passwords_do_not_match'));
      return;
    }

    setState(() => isLoading = true);
    debugPrint('Calling AuthService.signup...');

    try {
      final result = await AuthService().signup(name, email, password);
      debugPrint('AuthService returned: $result');

      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result['message'])));

      // Optionally, navigate back to login after signup
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Signup Error Caught: $e'); // LOG ERROR
      if (!mounted) return;

      setState(() => isLoading = false);

      final displayError = e.toString().replaceFirst('Exception: ', '');
      final lower = displayError.toLowerCase();
      if (lower.contains('email already exists')) {
        setState(() => _emailError = lp.translate('email_exists'));
        return;
      }
      if (lower.contains('invalid email address') ||
          lower.contains('email domain not valid')) {
        setState(() => _emailError = lp.translate('email_invalid'));
        return;
      }
      setState(() => _formError = displayError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lp = context.watch<LanguageProvider>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : Colors.white,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Back Button
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark
                            ? AppColors.textWhite
                            : AppColors.lightMainText,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // App Logo
                  Hero(
                    tag: 'logo',
                    child: Image.asset(
                      isDark
                          ? 'assets/images/logo_dark-.png'
                          : 'assets/images/logo_ligh.png',
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.textWhite
                          : AppColors.lightMainText,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Signup Form
                  AuthFormContainer(
                    child: Column(
                      children: [
                        AuthInputField(
                          controller: _nameController,
                          label: lp.translate('full_name'),
                          hintText: lp.translate('full_name'),
                          prefixIcon: Icons.person_outline,
                          onChanged: (_) {
                            if (_nameError != null) {
                              setState(() => _nameError = null);
                            }
                          },
                        ),
                        if (_nameError != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _nameError!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        AuthInputField(
                          controller: _emailController,
                          label: lp.translate('email_address'),
                          hintText: lp.translate('email_address'),
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) {
                            if (_emailError != null) {
                              setState(() => _emailError = null);
                            }
                          },
                        ),
                        if (_emailError != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _emailError!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        AuthInputField(
                          controller: _passwordController,
                          label: lp.translate('password'),
                          hintText: lp.translate('password'),
                          prefixIcon: Icons.lock_outline,
                          obscureText: !_passwordVisible,
                          suffixIcon: _passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          onSuffixTap: () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                          onChanged: (_) {
                            if (_passwordError != null) {
                              setState(() => _passwordError = null);
                            }
                          },
                        ),
                        if (_passwordError != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _passwordError!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        AuthInputField(
                          controller: _confirmPasswordController,
                          label: lp.translate('confirm_password'),
                          hintText: lp.translate('confirm_password'),
                          prefixIcon: Icons.lock_outline,
                          obscureText: !_confirmPasswordVisible,
                          suffixIcon: _confirmPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          onSuffixTap: () => setState(
                            () => _confirmPasswordVisible =
                                !_confirmPasswordVisible,
                          ),
                          onChanged: (_) {
                            if (_confirmPasswordError != null) {
                              setState(() => _confirmPasswordError = null);
                            }
                          },
                        ),
                        if (_confirmPasswordError != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _confirmPasswordError!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 30),
                        AuthPrimaryButton(
                          text: isLoading
                              ? lp.translate('processing')
                              : lp.translate('sign_up'),
                          onPressed: isLoading
                              ? () {}
                              : _signup, // prevents null error
                        ),
                        if (_formError != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.redAccent,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _formError!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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
