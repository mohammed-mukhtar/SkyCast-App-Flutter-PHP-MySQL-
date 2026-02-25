import 'package:flutter/material.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/widgets/glass_container.dart';

class GlassButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double? height;
  final bool isPrimary;

  const GlassButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height = 50,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onPressed,
      child: GlassContainer(
        width: width,
        height: height,
        borderRadius: 25,
        opacity: isPrimary ? (isDark ? 0.2 : 0.8) : (isDark ? 0.1 : 0.1),
        border: Border.all(
          color: isPrimary
              ? AppColors.accentAmber.withValues(alpha: isDark ? 0.5 : 1.0)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : AppColors.lightInputBorder),
          width: 1.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isPrimary
                  ? (isDark ? AppColors.accentAmber : Colors.white)
                  : (isDark ? AppColors.textWhite : AppColors.lightMainText),
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
