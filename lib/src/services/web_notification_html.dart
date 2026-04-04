// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

Future<void> showWebNotification(String title, String body) async {
  if (html.Notification.permission == 'granted') {
    try {
      html.Notification(title, body: body, icon: 'assets/images/pigeon_icon_hq.png');
    } catch (e) {
      // Chrome on mobile requires Service Worker
      html.window.navigator.serviceWorker?.ready.then((registration) {
        registration.showNotification(title, {'body': body, 'icon': 'assets/images/pigeon_icon_hq.png'});
      });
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
