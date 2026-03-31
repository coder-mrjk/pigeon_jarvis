// PIGEON™ — Device Info Helper
// Collects device metadata using device_info_plus

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Collects device metadata for session tracking.
/// Returns a Map with keys: deviceModel, osName, osVersion, platform, browser
class DeviceInfoHelper {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Collects current device info and returns a metadata map.
  static Future<Map<String, String>> collectDeviceInfo() async {
    try {
      if (kIsWeb) {
        return await _collectWebInfo();
      }

      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return await _collectAndroidInfo();
        case TargetPlatform.iOS:
          return await _collectIOSInfo();
        case TargetPlatform.macOS:
          return await _collectMacOSInfo();
        case TargetPlatform.windows:
          return await _collectWindowsInfo();
        case TargetPlatform.linux:
          return await _collectLinuxInfo();
        default:
          return _fallbackInfo();
      }
    } catch (e) {
      debugPrint('DeviceInfoHelper error: $e');
      return _fallbackInfo();
    }
  }

  static Future<Map<String, String>> _collectAndroidInfo() async {
    final info = await _deviceInfo.androidInfo;
    final model = info.model; // e.g. "Pixel 7"
    final brand = info.brand; // e.g. "Google"
    final version = info.version.release; // e.g. "14"

    // Build a friendly device model name
    String deviceModel = model;
    if (brand.isNotEmpty && !model.toLowerCase().startsWith(brand.toLowerCase())) {
      deviceModel = '$brand $model';
    }

    return {
      'deviceModel': deviceModel,
      'osName': 'Android',
      'osVersion': version,
      'platform': 'android',
      'browser': '',
    };
  }

  static Future<Map<String, String>> _collectIOSInfo() async {
    final info = await _deviceInfo.iosInfo;
    final model = info.utsname.machine; // e.g. "iPhone14,5"
    final name = info.name; // e.g. "John's iPhone"
    final systemVersion = info.systemVersion; // e.g. "17.2"

    // Use the user-facing device name if available
    String deviceModel = name.isNotEmpty ? name : _friendlyIOSModel(model);

    return {
      'deviceModel': deviceModel,
      'osName': 'iOS',
      'osVersion': systemVersion,
      'platform': 'ios',
      'browser': '',
    };
  }

  static Future<Map<String, String>> _collectMacOSInfo() async {
    final info = await _deviceInfo.macOsInfo;
    final model = info.model; // e.g. "MacBookAir10,1"
    final computerName = info.computerName; // e.g. "MacBook Air"
    final majorVersion = info.majorVersion;
    final minorVersion = info.minorVersion;

    String deviceModel = computerName.isNotEmpty ? computerName : model;
    String version = '$majorVersion.$minorVersion';

    return {
      'deviceModel': deviceModel,
      'osName': 'macOS',
      'osVersion': version,
      'platform': 'macos',
      'browser': '',
    };
  }

  static Future<Map<String, String>> _collectWindowsInfo() async {
    final info = await _deviceInfo.windowsInfo;
    final computerName = info.computerName;
    final majorVersion = info.majorVersion;
    final buildNumber = info.buildNumber;

    String version = '$majorVersion (Build $buildNumber)';

    return {
      'deviceModel': computerName.isNotEmpty ? computerName : 'Windows PC',
      'osName': 'Windows',
      'osVersion': version,
      'platform': 'windows',
      'browser': '',
    };
  }

  static Future<Map<String, String>> _collectLinuxInfo() async {
    final info = await _deviceInfo.linuxInfo;
    final prettyName = info.prettyName; // e.g. "Ubuntu 22.04"
    final name = info.name;

    return {
      'deviceModel': 'Linux PC',
      'osName': name.isNotEmpty ? name : 'Linux',
      'osVersion': prettyName,
      'platform': 'linux',
      'browser': '',
    };
  }

  static Future<Map<String, String>> _collectWebInfo() async {
    final info = await _deviceInfo.webBrowserInfo;
    final browserName = _friendlyBrowserName(info.browserName.name);
    final platform = info.platform ?? 'Web';

    // Try to extract OS from platform string
    String osName = 'Web';
    String osVersion = '';
    if (platform.contains('Mac')) {
      osName = 'macOS';
    } else if (platform.contains('Win')) {
      osName = 'Windows';
    } else if (platform.contains('Linux')) {
      osName = 'Linux';
    } else if (platform.contains('Android')) {
      osName = 'Android';
    } else if (platform.contains('iPhone') || platform.contains('iPad')) {
      osName = 'iOS';
    }

    return {
      'deviceModel': '',
      'osName': osName,
      'osVersion': osVersion,
      'platform': 'web',
      'browser': browserName,
    };
  }

  static Map<String, String> _fallbackInfo() {
    return {
      'deviceModel': 'Unknown Device',
      'osName': 'Unknown',
      'osVersion': '',
      'platform': 'unknown',
      'browser': '',
    };
  }

  static String _friendlyBrowserName(String name) {
    switch (name.toLowerCase()) {
      case 'chrome':
        return 'Chrome';
      case 'firefox':
        return 'Firefox';
      case 'safari':
        return 'Safari';
      case 'edge':
        return 'Edge';
      case 'opera':
        return 'Opera';
      default:
        return name.isNotEmpty ? name : 'Browser';
    }
  }

  static String _friendlyIOSModel(String machine) {
    // Basic mapping — in production you'd use a full lookup table
    if (machine.startsWith('iPhone')) return 'iPhone';
    if (machine.startsWith('iPad')) return 'iPad';
    if (machine.startsWith('iPod')) return 'iPod';
    return machine;
  }
}
