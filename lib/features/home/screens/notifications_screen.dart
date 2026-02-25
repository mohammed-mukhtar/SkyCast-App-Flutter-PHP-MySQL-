import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/data/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Mark all as read when opening the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = context.read<NotificationService>();
      for (var notif in service.notifications) {
        if (!notif.isRead) {
          service.markAsRead(notif.id);
        }
      }
    });
  }

  void _clearAll() {
    context.read<NotificationService>().clearAll();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.read<LanguageProvider>().translate('notifications_cleared'),
        ),
        backgroundColor: AppColors.accentAmber,
      ),
    );
  }

  void _removeNotification(int index) {
    context.read<NotificationService>().removeNotification(index);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.read<LanguageProvider>().translate('notification_removed'),
        ),
        backgroundColor: AppColors.accentAmber,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.arrow_back,
                            color: isDark
                                ? Colors.white
                                : AppColors.lightMainText,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          context.watch<LanguageProvider>().translate(
                            'notifications',
                          ),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : AppColors.lightMainText,
                          ),
                        ),
                      ],
                    ),
                    if (context
                        .watch<NotificationService>()
                        .notifications
                        .isNotEmpty)
                      TextButton(
                        onPressed: _clearAll,
                        child: Text(
                          context.watch<LanguageProvider>().translate(
                            'clear_all',
                          ),
                          style: TextStyle(
                            color: isDark
                                ? AppColors.accentAmber
                                : AppColors.lightPrimaryButton,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Consumer<NotificationService>(
                builder: (context, service, child) {
                  if (service.permissionGranted) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(14),
                      opacity: isDark ? 0.1 : 0.05,
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            color:
                                isDark ? Colors.white70 : AppColors.lightError,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Notifications are disabled. Enable to see alerts.',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.lightSecondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await context
                                  .read<NotificationService>()
                                  .requestPermission();
                              if (!context.mounted) return;
                              final granted = context
                                  .read<NotificationService>()
                                  .permissionGranted;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    granted
                                        ? 'Notifications enabled'
                                        : 'Permission denied',
                                  ),
                                  backgroundColor: granted
                                      ? AppColors.accentAmber
                                      : Colors.redAccent,
                                ),
                              );
                            },
                            child: const Text('Enable'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: Consumer<NotificationService>(
                  builder: (context, notificationService, child) {
                    final notifications = notificationService.notifications;
                    if (notifications.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 60,
                              color: isDark
                                  ? Colors.white24
                                  : AppColors.lightInputHint.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              context.watch<LanguageProvider>().translate(
                                'no_notifications',
                              ),
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.lightSecondaryText,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notif = notifications[index];
                        final isAlert = notif.type == 'alert';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: Dismissible(
                            key: Key(notif.id),
                            background: Container(
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) {
                              _removeNotification(index);
                            },
                            child: GlassContainer(
                              padding: const EdgeInsets.all(15),
                              opacity: isDark ? 0.1 : 0.05,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isAlert
                                        ? Colors.redAccent.withValues(
                                            alpha: 0.2,
                                          )
                                        : (isDark
                                                  ? AppColors.accentAmber
                                                  : AppColors
                                                        .lightPrimaryButton)
                                              .withValues(alpha: 0.2),
                                    child: Icon(
                                      isAlert
                                          ? Icons.warning_amber_rounded
                                          : Icons.wb_sunny,
                                      color: isAlert
                                          ? Colors.redAccent
                                          : (isDark
                                                ? AppColors.accentAmber
                                                : AppColors.lightPrimaryButton),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          notif.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isAlert
                                                ? (isDark
                                                      ? Colors.redAccent
                                                      : AppColors.lightError)
                                                : (isDark
                                                      ? Colors.white
                                                      : AppColors
                                                            .lightMainText),
                                          ),
                                        ),
                                        Text(
                                          notif.body,
                                          style: TextStyle(
                                            color: isDark
                                                ? Colors.white70
                                                : AppColors.lightSecondaryText,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _formatNotifTime(notif.timestamp),
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white38
                                          : AppColors.lightInputHint,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatNotifTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
