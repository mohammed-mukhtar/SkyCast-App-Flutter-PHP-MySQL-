import 'package:flutter/material.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/widgets/glass_container.dart';

class GlassTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType keyboardType;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;

  const GlassTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.autofillHints,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer(
      width: double.infinity,
      borderRadius: 15,
      opacity: isDark ? 0.1 : 0.05,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        onChanged: onChanged,
        style: TextStyle(
          color: isDark ? AppColors.textWhite : AppColors.lightMainText,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            prefixIcon,
            color: isDark
                ? AppColors.textWhite70
                : AppColors.lightSecondaryText,
          ),
          suffixIcon: suffixIcon == null
              ? null
              : IconButton(
                  icon: Icon(
                    suffixIcon,
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                  ),
                  onPressed: onSuffixTap,
                ),
          hintText: hintText,
          hintStyle: TextStyle(
            color: isDark ? AppColors.textWhite50 : AppColors.lightInputHint,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
