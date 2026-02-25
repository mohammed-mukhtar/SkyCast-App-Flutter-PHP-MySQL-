import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/features/auth/screens/signup_password_screen.dart';

class SignupNameScreen extends StatefulWidget {
  final String email;
  const SignupNameScreen({super.key, required this.email});

  @override
  State<SignupNameScreen> createState() => _SignupNameScreenState();
}

class _SignupNameScreenState extends State<SignupNameScreen> {
  final _nameController = TextEditingController();
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _next() {
    final name = _nameController.text.trim();
    final lp = context.read<LanguageProvider>();

    setState(() => _nameError = null);

    if (name.isEmpty) {
      setState(() => _nameError = lp.translate('name_required'));
      return;
    }
    if (name.length < 3) {
      setState(() => _nameError = lp.translate('name_min'));
      return;
    }
    if (_looksLikeEmail(name)) {
      setState(() => _nameError = lp.translate('name_not_email'));
      return;
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(name)) {
      setState(() => _nameError = lp.translate('name_letters'));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignupPasswordScreen(email: widget.email, name: name),
      ),
    );
  }

  bool _looksLikeEmail(String value) {
    if (!value.contains('@')) return false;
    try {
      final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');
      return emailRegex.hasMatch(value);
    } catch (_) {
      return true;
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
                  lp.translate('signup_name_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lp.translate('signup_name_desc'),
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
                        Text(
                          _nameError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                      AuthPrimaryButton(
                        text: lp.translate('next_button'),
                        onPressed: _next,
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
