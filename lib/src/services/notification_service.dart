import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'web_notification_stub.dart' if (dart.library.html) 'web_notification_html.dart' as web_notif;

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) {
      _initialized = true;
      return;
    }

    // Initialization Settings for Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Initialization Settings for iOS/macOS
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );
    
    _initialized = true;
  }

  /// Request System Notification Permission
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      return await web_notif.requestWebNotificationPermission();
    }
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Check current status
  Future<bool> isPermissionGranted() async {
    if (kIsWeb) {
      return await web_notif.checkWebNotificationPermission();
    }
    return await Permission.notification.isGranted;
  }

  /// Check if we should show the initial prompt (only once per install)
  Future<bool> shouldShowInitialPrompt() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('has_asked_notification_param') ?? false;
    return !hasAsked;
  }

  /// Mark the initial prompt as shown
  Future<void> markInitialPromptShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_asked_notification_param', true);
  }

  /// Show a local notification message
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) {
      await web_notif.showWebNotification(title, body);
      return;
    }
    
    if (!await isPermissionGranted()) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'pigeon_messages',
      'Pigeon Messages',
      channelDescription: 'Notifications for new Pigeon messages',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    
    const DarwinNotificationDetails darwinPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: darwinPlatformChannelSpecifics,
      macOS: darwinPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }
}
