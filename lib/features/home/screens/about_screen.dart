import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final languageProvider = context.watch<LanguageProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : AppColors.lightBackground,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : AppColors.lightMainText,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      languageProvider.translate('about_title'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.lightMainText,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : AppColors.lightPrimaryButton.withValues(
                                  alpha: 0.05,
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: Hero(
                          tag: 'logo',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: Image.asset(
                              isDark
                                  ? 'assets/images/logo_dark-.png'
                                  : 'assets/images/logo_ligh.png',
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        languageProvider.translate('app_title'),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : AppColors.lightMainText,
                        ),
                      ),
                      // Removed redundant app_version text here
                      const SizedBox(height: 40),
                      GlassContainer(
                        padding: const EdgeInsets.all(20),
                        opacity: isDark ? 0.1 : 0.05,
                        child: Text(
                          languageProvider.translate('app_description'),
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : AppColors.lightMainText,
                            fontSize: 16,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 30),
                      GlassContainer(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        opacity: isDark ? 0.1 : 0.05,
                        child: Column(
                          children: [
                            _buildInfoTile(
                              context,
                              languageProvider.translate('developer'),
                              'Team SkyCast',
                              isDark,
                            ),
                            Divider(
                              color: isDark
                                  ? Colors.white10
                                  : AppColors.lightInputHint.withValues(
                                      alpha: 0.1,
                                    ),
                              indent: 20,
                              endIndent: 20,
                            ),
                            _buildInfoTile(
                              context,
                              languageProvider.translate('contact'),
                              ' skycast.noreply@gmail.com',
                              isDark,
                            ),
                            Divider(
                              color: isDark
                                  ? Colors.white10
                                  : AppColors.lightInputHint.withValues(
                                      alpha: 0.1,
                                    ),
                              indent: 20,
                              endIndent: 20,
                            ),
                            _buildInfoTile(
                              context,
                              languageProvider.translate('website'),
                              'www.skycast.com',
                              isDark,
                            ),
                            Divider(
                              color: isDark
                                  ? Colors.white10
                                  : AppColors.lightInputHint.withValues(
                                      alpha: 0.1,
                                    ),
                              indent: 20,
                              endIndent: 20,
                            ),
                            _buildInfoTile(
                              context,
                              languageProvider.translate('version_label'),
                              languageProvider.translate('app_version'),
                              isDark,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        '© 2026 SkyCast. All rights reserved.',
                        style: TextStyle(
                          color: isDark
                              ? Colors.white38
                              : AppColors.lightInputHint,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context,
    String title,
    String value,
    bool isDark,
  ) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white70 : AppColors.lightSecondaryText,
          fontSize: 14,
        ),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.lightMainText,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
