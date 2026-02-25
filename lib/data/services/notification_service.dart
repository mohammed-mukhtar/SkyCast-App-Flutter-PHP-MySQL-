import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/data/models/notification_model.dart';
import 'package:skycast/data/services/alert_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final List<NotificationModel> _notifications = [];
  static const String _prefKey = 'notifications_history';
  bool _permissionGranted = false;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get permissionGranted => _permissionGranted;

  Future<void> init() async {
    // Initialize timezones
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap if needed
      },
    );

    await _requestPermissionsIfNeeded();
    await _loadNotifications();
  }

  Future<void> _requestPermissionsIfNeeded() async {
    // Android 13+ needs runtime permission. iOS uses Darwin settings above.
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted =
          await androidPlugin.requestNotificationsPermission() ?? false;
      _permissionGranted = granted;
      notifyListeners();
      return;
    }
    // Non-Android platforms: assume permissions are handled elsewhere.
    _permissionGranted = true;
  }

  Future<void> requestPermission() async {
    await _requestPermissionsIfNeeded();
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notificationsJson = prefs.getString(_prefKey);
    if (notificationsJson != null) {
      final List<dynamic> decoded = jsonDecode(notificationsJson);
      _notifications.clear();
      _notifications.addAll(
        decoded.map((item) => NotificationModel.fromJson(item)).toList(),
      );
      // Sort by newest first
      _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      notifyListeners();
    }
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      _notifications.map((n) => n.toJson()).toList(),
    );
    await prefs.setString(_prefKey, encoded);
  }

  Future<void> showNotification({
    required String title,
    required String body,
    String type = 'info',
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'skycast_alerts',
          'SkyCast Weather Alerts',
          channelDescription: 'Notifications for weather changes and alerts',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(),
    );

    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _notificationsPlugin.show(id, title, body, platformChannelSpecifics);

    await addNotification(
      NotificationModel(
        id: id.toString(),
        title: title,
        body: body,
        timestamp: DateTime.now(),
        type: type,
      ),
    );
  }

  bool _isDuplicateNotification(String title, String body) {
    final now = DateTime.now();
    return _notifications.any(
      (n) =>
          n.title == title &&
          n.body == body &&
          now.difference(n.timestamp).inHours < 6,
    );
  }

  Future<int> addAlertNotifications(List<dynamic> alerts) async {
    int added = 0;
    for (final alert in alerts) {
      if (alert is! Map) continue;
      final title =
          (alert['event'] ?? alert['headline'] ?? 'Weather Alert').toString();
      final body =
          (alert['headline'] ?? alert['desc'] ?? alert['instruction'] ?? '')
              .toString();
      if (body.isEmpty) continue;
      if (_isDuplicateNotification(title, body)) continue;
      await showNotification(title: title, body: body, type: 'alert');
      added++;
    }
    return added;
  }

  Future<int> checkWeatherAlerts(String city) async {
    final service = AlertService();
    final alerts = await service.getAlerts(city);
    return addAlertNotifications(
      alerts
          .map(
            (a) => {
              'event': a.event,
              'headline': a.headline,
              'desc': a.description,
              'instruction': a.instruction,
            },
          )
          .toList(),
    );
  }

  Future<void> addNotification(NotificationModel notification) async {
    _notifications.insert(0, notification);
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> removeNotification(int index) async {
    if (index >= 0 && index < _notifications.length) {
      _notifications.removeAt(index);
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    _notifications.clear();
    await _saveNotifications();
    notifyListeners();
  }
}
