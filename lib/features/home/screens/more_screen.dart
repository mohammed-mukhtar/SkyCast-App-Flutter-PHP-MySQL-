import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/features/home/screens/about_screen.dart';
import 'package:skycast/features/home/screens/notifications_screen.dart';
import 'package:skycast/features/home/screens/profile_screen.dart';
import 'package:skycast/features/home/screens/settings_screen.dart';
import 'package:skycast/data/services/notification_service.dart';

class MoreScreen extends StatelessWidget {
  final Map<String, dynamic>? initialContext;
  final Function(int index)? onTabSelected;
  const MoreScreen({super.key, this.initialContext, this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.deepNavyGradient : null,
        color: isDark ? null : AppColors.lightBackground,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.watch<LanguageProvider>().translate('more_options'),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWhite : AppColors.lightMainText,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    _buildMenuButton(
                      context,
                      Icons.person,
                      context.watch<LanguageProvider>().translate('profile'),
                      isDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildMenuButton(
                      context,
                      Icons.settings,
                      context.watch<LanguageProvider>().translate(
                        'settings_title',
                      ),
                      isDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Consumer<NotificationService>(
                      builder: (context, notificationService, child) {
                        final unreadCount = notificationService.unreadCount;
                        return _buildMenuButton(
                          context,
                          Icons.notifications,
                          context.watch<LanguageProvider>().translate(
                            'notifications',
                          ),
                          isDark,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationsScreen(),
                              ),
                            );
                          },
                          badgeCount: unreadCount,
                        );
                      },
                    ),
                    const SizedBox(height: 15),
                    _buildMenuButton(
                      context,
                      Icons.info,
                      context.watch<LanguageProvider>().translate(
                        'about_title',
                      ),
                      isDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String label,
    bool isDark,
    VoidCallback onTap, {
    int badgeCount = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: GlassContainer(
        height: 60,
        opacity: isDark ? 0.1 : 0.05,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: isDark ? AppColors.textWhite : AppColors.lightMainText,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isDark ? AppColors.textWhite : AppColors.lightMainText,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: isDark
                  ? AppColors.textWhite50
                  : AppColors.lightSecondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
