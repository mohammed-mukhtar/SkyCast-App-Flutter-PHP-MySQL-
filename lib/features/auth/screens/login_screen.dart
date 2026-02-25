import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/forgot_password_screen.dart';
import 'package:skycast/features/auth/screens/signup_email_screen.dart';
import 'package:skycast/features/home/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;
  bool _passwordVisible = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  // ---------------- LOGIN FUNCTION ----------------
  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    debugPrint('LoginScreen: Attempting login for $email');

    setState(() {
      _emailError = null;
      _passwordError = null;
      _formError = null;
    });

    if (email.isEmpty) {
      setState(() => _emailError = 'Email is required.');
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _emailError = 'Please enter a valid email address.');
      return;
    }

    if (password.isEmpty) {
      setState(() => _passwordError = 'Password is required.');
      return;
    }

    if (password.length < 6) {
      setState(() => _passwordError = 'Password must be at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      debugPrint('LoginScreen: Calling AuthService...');
      final result = await AuthService().login(email, password);
      debugPrint('LoginScreen: Success, result message: ${result['message']}');

      if (!mounted) return;

      // Save user details to SharedPreferences for ProfileScreen
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', result['user']['id'] ?? 1);
      await prefs.setString(
        'user_name',
        result['user']['name'] ?? 'Mohammed Mukhtar',
      );
      await prefs.setString('user_email', result['user']['email'] ?? email);
      await prefs.setBool('has_completed_onboarding', true);

      if (!mounted) return;

      setState(() => isLoading = false);

      // Navigate safely
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Login Success!'),
          backgroundColor: Colors.green.withValues(alpha: 0.8),
        ),
      );
    } catch (e) {
      debugPrint('LoginScreen Error Caught: $e');
      if (!mounted) return;

      setState(() => isLoading = false);

      // Clean up the error message for the UI
      String displayError = e.toString().replaceFirst('Exception: ', '');

      final lower = displayError.toLowerCase();
      if (lower.contains('email not registered') ||
          lower.contains('user not found')) {
        setState(() => _emailError = context
            .read<LanguageProvider>()
            .translate('email_not_registered'));
        return;
      }
      if (lower.contains('incorrect password') ||
          lower.contains('invalid password')) {
        setState(() => _passwordError = context
            .read<LanguageProvider>()
            .translate('wrong_password'));
        return;
      }

      setState(() => _formError = displayError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Hero(
                    tag: 'logo',
                    child: Image.asset(
                      isDark
                          ? 'assets/images/logo_dark-.png'
                          : 'assets/images/logo_ligh.png',
                      height: 100,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.watch<LanguageProvider>().translate('welcome_back'),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.textWhite
                          : AppColors.lightMainText,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Login Form Card
                  AuthFormContainer(
                    child: Column(
                      children: [
                        AuthInputField(
                          controller: _emailController,
                          label: context.watch<LanguageProvider>().translate(
                            'email_address',
                          ),
                          hintText: context.watch<LanguageProvider>().translate(
                            'email_address',
                          ),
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
                          label: context.watch<LanguageProvider>().translate(
                            'password',
                          ),
                          hintText: context.watch<LanguageProvider>().translate(
                            'password',
                          ),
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
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              context.watch<LanguageProvider>().translate(
                                'forgot_password',
                              ),
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.accentAmber
                                    : AppColors.lightPrimaryButton,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AuthPrimaryButton(
                          text: isLoading
                              ? context.watch<LanguageProvider>().translate(
                                  'signing_in',
                                )
                              : context.watch<LanguageProvider>().translate(
                                  'sign_in',
                                ),
                          onPressed: isLoading ? () {} : _login,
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

                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      if (!mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignupEmailScreen(),
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: context.watch<LanguageProvider>().translate(
                          'no_account',
                        ),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textWhite70
                              : AppColors.lightSecondaryText,
                        ),
                        children: [
                          TextSpan(text: ' '),
                          TextSpan(
                            text: context.watch<LanguageProvider>().translate(
                              'sign_up',
                            ),
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.accentAmber
                                  : AppColors.lightPrimaryButton,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
