import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/signup_verify_otp_screen.dart';

class SignupEmailScreen extends StatefulWidget {
  const SignupEmailScreen({super.key});

  @override
  State<SignupEmailScreen> createState() => _SignupEmailScreenState();
}

class _SignupEmailScreenState extends State<SignupEmailScreen> {
  final _emailController = TextEditingController();
  bool isLoading = false;
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    final email = _emailController.text.trim();
    final lp = context.read<LanguageProvider>();

    setState(() => _emailError = null);

    if (email.isEmpty) {
      setState(() => _emailError = lp.translate('please_enter_email'));
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _emailError = lp.translate('email_invalid'));
      return;
    }
    final domain = email.split('@').last.toLowerCase();
    const typoDomains = {
      'gmail.co',
      'gmail.con',
      'gmal.com',
      'gmial.com',
      'gmaill.com',
    };
    if (typoDomains.contains(domain)) {
      setState(() => _emailError = lp.translate('email_typo_gmail'));
      return;
    }

    setState(() => isLoading = true);

    try {
      await AuthService().sendSignupOtp(email);
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification code sent to your email')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SignupVerifyOtpScreen(email: email)),
      );
    } catch (e) {
      if (!mounted) return;
      final displayError = e.toString().replaceFirst('Exception: ', '');
      final cleanError = displayError.split('|').first;
      final remaining = _extractRemainingSeconds(displayError);
      if (_isCooldown(cleanError)) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('We sent a code less than a minute ago. Please use it.'),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SignupVerifyOtpScreen(
              email: email,
              initialResendSeconds: remaining ?? 30,
            ),
          ),
        );
        return;
      }
      setState(() {
        isLoading = false;
        _emailError = cleanError;
      });
    }
  }

  bool _isCooldown(String message) {
    return message.toLowerCase().contains(
          'please wait before requesting another code',
        );
  }

  int? _extractRemainingSeconds(String message) {
    if (!message.contains('|')) return null;
    final parts = message.split('|');
    if (parts.length < 2) return null;
    return int.tryParse(parts[1]);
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
                  lp.translate('signup_email_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lp.translate('signup_email_desc'),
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
                        Text(
                          _emailError!,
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
                            : lp.translate('send_code'),
                        onPressed: isLoading ? () {} : _sendOtp,
                      ),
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
