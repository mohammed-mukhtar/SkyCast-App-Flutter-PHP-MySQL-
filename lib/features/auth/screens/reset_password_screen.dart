import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  bool isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  String _cleanError(dynamic e) {
    String msg = e.toString();
    if (msg.startsWith('Exception: ')) msg = msg.substring(11);
    if (msg.contains('|')) msg = msg.split('|').first;
    return msg;
  }

  void _resetPassword() async {
    final otp = widget.otp.trim();
    final email = widget.email.trim();
    final password = _passwordController.text;
    final lp = context.read<LanguageProvider>();

    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (password.isEmpty) {
      setState(() => _errorMessage = lp.translate('fill_all_fields'));
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await AuthService().resetPassword(email, otp, password);
      if (!mounted) return;

      setState(() {
        isLoading = false;
        _successMessage = result['message'] ?? lp.translate('reset_success');
      });

      // Short delay so user can see the success message, then go to login
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _errorMessage = _cleanError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lp = context.watch<LanguageProvider>();
    final textColor = isDark ? AppColors.textWhite : AppColors.lightMainText;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : Colors.white,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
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
                  lp.translate('reset_password_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Enter your new password below',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 30),
                AuthFormContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthInputField(
                        controller: _passwordController,
                        label: lp.translate('new_password'),
                        hintText: lp.translate('new_password_hint'),
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                      ),
                      const SizedBox(height: 30),
                      AuthPrimaryButton(
                        text: isLoading
                            ? lp.translate('resetting')
                            : lp.translate('reset_password_button'),
                        onPressed: isLoading ? () {} : _resetPassword,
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
