import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';

class SignupPasswordScreen extends StatefulWidget {
  final String email;
  final String name;
  const SignupPasswordScreen({super.key, required this.email, required this.name});

  @override
  State<SignupPasswordScreen> createState() => _SignupPasswordScreenState();
}

class _SignupPasswordScreenState extends State<SignupPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool isLoading = false;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _formError;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _createAccount() async {
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final lp = context.read<LanguageProvider>();

    setState(() {
      _passwordError = null;
      _confirmPasswordError = null;
      _formError = null;
    });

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

    try {
      final result = await AuthService().signup(
        widget.name,
        widget.email,
        password,
      );
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Account created')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _formError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lp = context.watch<LanguageProvider>();
    final textColor = isDark ? AppColors.textWhite : AppColors.lightMainText;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : Colors.white,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: textColor),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                Text(
                  lp.translate('signup_password_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lp.translate('signup_password_desc'),
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 40),
                AuthFormContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        Text(
                          _passwordError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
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
                        Text(
                          _confirmPasswordError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                      AuthPrimaryButton(
                        text: isLoading
                            ? lp.translate('processing')
                            : lp.translate('create_account'),
                        onPressed: isLoading ? () {} : _createAccount,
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
    );
  }
}
