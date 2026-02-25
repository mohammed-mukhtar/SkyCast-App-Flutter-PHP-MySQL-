import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/verify_otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String _cleanError(dynamic e) {
    String msg = e.toString();
    if (msg.startsWith('Exception: ')) msg = msg.substring(11);
    if (msg.contains('|')) msg = msg.split('|').first;
    return msg;
  }

  int? _extractRemainingSeconds(dynamic e) {
    String msg = e.toString();
    if (msg.startsWith('Exception: ')) msg = msg.substring(11);
    if (!msg.contains('|')) return null;
    final parts = msg.split('|');
    if (parts.length < 2) return null;
    return int.tryParse(parts[1]);
  }

  bool _isCooldown(String message) {
    return message.toLowerCase().contains(
          'please wait before requesting another code',
        );
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  void _requestReset() async {
    final email = _emailController.text.trim();
    final lp = context.read<LanguageProvider>();

    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (email.isEmpty) {
      setState(() => _errorMessage = lp.translate('please_enter_email'));
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = lp.translate('invalid_email'));
      return;
    }

    setState(() => isLoading = true);

    try {
      await AuthService().sendOtp(email);
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _successMessage = lp.translate('check_email_for_code');
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => VerifyOtpScreen(email: email)),
      );
    } catch (e) {
      if (!mounted) return;
      final clean = _cleanError(e);
      final remaining = _extractRemainingSeconds(e);
      if (_isCooldown(clean)) {
        setState(() {
          isLoading = false;
          _errorMessage = null;
          _successMessage = lp.translate('check_email_for_code');
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('We sent a code less than a minute ago. Please use it.'),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyOtpScreen(
              email: email,
              initialResendSeconds: remaining ?? 30,
            ),
          ),
        );
        return;
      }
      setState(() {
        isLoading = false;
        _errorMessage = clean;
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
                  lp.translate('forgot_password_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lp.translate('enter_email_reset'),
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
                      ),
                      const SizedBox(height: 30),
                      AuthPrimaryButton(
                        text: isLoading
                            ? lp.translate('processing')
                            : lp.translate('send_reset_token'),
                        onPressed: isLoading ? () {} : _requestReset,
                      ),
                      if (_errorMessage != null) ...[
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
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_successMessage != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: Colors.greenAccent,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _successMessage!,
                                style: const TextStyle(
                                  color: Colors.greenAccent,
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
