// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

Future<void> showWebNotification(String title, String body) async {
  if (html.Notification.permission == 'granted') {
    try {
      final registration = await html.window.navigator.serviceWorker?.ready;
      if (registration != null) {
        registration.showNotification(title, {'body': body, 'icon': 'assets/images/pigeon_icon_hq.png'});
        return;
      }
    } catch (e) {
      // Ignore service worker errors and fallback
    }

    try {
      html.Notification(title, body: body, icon: 'assets/images/pigeon_icon_hq.png');
    } catch (e) {
      // Failed to show notification
    }
  }
}

Future<bool> requestWebNotificationPermission() async {
  final perm = await html.Notification.requestPermission();
  return perm == 'granted';
}

Future<bool> checkWebNotificationPermission() async {
  return html.Notification.permission == 'granted';
}
