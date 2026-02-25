import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:flutter/services.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/signup_name_screen.dart';

class SignupVerifyOtpScreen extends StatefulWidget {
  final String email;
  final int initialResendSeconds;
  const SignupVerifyOtpScreen({
    super.key,
    required this.email,
    this.initialResendSeconds = 30,
  });

  @override
  State<SignupVerifyOtpScreen> createState() => _SignupVerifyOtpScreenState();
}

class _SignupVerifyOtpScreenState extends State<SignupVerifyOtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );
  bool isLoading = false;
  String? _errorMessage;
  static const int _resendCooldownSeconds = 30;
  Timer? _resendTimer;
  int _resendSeconds = 0;

  @override
  void initState() {
    super.initState();
    final startSeconds = widget.initialResendSeconds > _resendCooldownSeconds
        ? _resendCooldownSeconds
        : widget.initialResendSeconds;
    _startResendTimer(startSeconds);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  int? _extractRemainingSeconds(dynamic e) {
    final msg = e.toString().replaceFirst('Exception: ', '');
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

  void _startResendTimer(int seconds) {
    _resendTimer?.cancel();
    if (seconds <= 0) {
      setState(() => _resendSeconds = 0);
      return;
    }
    final capped = seconds > _resendCooldownSeconds
        ? _resendCooldownSeconds
        : seconds;
    setState(() => _resendSeconds = capped);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String _getOtp() {
    return _otpControllers.map((c) => c.text.trim()).join();
  }

  Future<void> _tryPasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 6) {
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = digits[i];
      }
      _otpFocusNodes[5].unfocus();
    }
  }

  void _handleOtpInput(int index, String value) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length >= 6 ? 5 : digits.length;
      _otpFocusNodes[nextIndex.clamp(0, 5)].requestFocus();
      return;
    }

    if (value.isNotEmpty) {
      if (index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _otpFocusNodes[index - 1].requestFocus();
      }
    }
  }

  void _verifyOtp() async {
    final otp = _getOtp();
    final lp = context.read<LanguageProvider>();

    if (otp.length != 6) {
      setState(() => _errorMessage = lp.translate('otp_invalid'));
      return;
    }

    setState(() {
      isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService().verifySignupOtp(widget.email, otp);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SignupNameScreen(email: widget.email),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _resendOtp() async {
    if (_resendSeconds > 0) return;
    setState(() => isLoading = true);
    try {
      await AuthService().sendSignupOtp(widget.email);
      if (!mounted) return;
      _startResendTimer(_resendCooldownSeconds);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new code has been sent to your email')),
      );
    } catch (e) {
      if (!mounted) return;
      final clean = e.toString().replaceFirst('Exception: ', '').split('|').first;
      if (_isCooldown(clean)) {
        final remaining = _extractRemainingSeconds(e);
        _startResendTimer(remaining ?? _resendCooldownSeconds);
      }
      setState(() => _errorMessage = clean);
    } finally {
      if (mounted) setState(() => isLoading = false);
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
                  lp.translate('verify_code_title'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lp.translate('verify_code_desc'),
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
                      Text(
                        lp.translate('enter_code'),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textWhite70
                              : AppColors.lightSecondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: 52,
                            height: 64,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : AppColors.lightFieldFill,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : AppColors.lightInputBorder,
                                  width: 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: TextField(
                                controller: _otpControllers[index],
                                focusNode: _otpFocusNodes[index],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                textAlignVertical: TextAlignVertical.center,
                                maxLength: 1,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  counterText: '',
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onTap: () {
                                  if (index == 0) {
                                    _tryPasteFromClipboard();
                                  }
                                },
                                onChanged: (value) => _handleOtpInput(
                                  index,
                                  value,
                                ),
                              ),
                            ),
                          );
                      }),
                    ),
                      const SizedBox(height: 30),
                      AuthPrimaryButton(
                        text: isLoading
                            ? lp.translate('processing')
                            : lp.translate('submit_code_button'),
                        onPressed: isLoading ? () {} : _verifyOtp,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: (isLoading || _resendSeconds > 0)
                            ? null
                            : _resendOtp,
                        child: Text(
                          _resendSeconds > 0
                              ? 'Resend in ${_resendSeconds}s'
                              : 'Resend Code',
                          style: TextStyle(
                            color: isDark
                                ? Colors.blue.shade300
                                : Colors.blue.shade700,
                          ),
                        ),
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
