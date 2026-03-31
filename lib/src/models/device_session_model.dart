// PIGEON™ — Device Session Model
// Tracks active login sessions across devices

class DeviceSession {
  final String sessionId;
  final String userId;
  final String email;
  final String loginMethod; // "google" | "email"
  final String deviceModel;
  final String osName;
  final String osVersion;
  final String platform; // "android" | "ios" | "macos" | "windows" | "web" | "linux"
  final String? browser;
  final String? appVersion;
  final DateTime loginTime;
  final DateTime lastActive;
  final String? ipAddress;
  final String? location;

  const DeviceSession({
    required this.sessionId,
    required this.userId,
    required this.email,
    required this.loginMethod,
    required this.deviceModel,
    required this.osName,
    required this.osVersion,
    required this.platform,
    this.browser,
    this.appVersion,
    required this.loginTime,
    required this.lastActive,
    this.ipAddress,
    this.location,
  });

  /// Human-readable device display name following formatting rules:
  /// - Android App:     "Poco X5 (Android 14) – App"
  /// - Android Browser: "Android 14 (Chrome)"
  /// - macOS App:       "MacBook Air M1 (macOS 14) – App"
  /// - macOS Browser:   "macOS 14 (Chrome)"
  /// - Web:             "Web (Chrome)"
  String get deviceDisplayName {
    final bool isApp = browser == null || browser!.isEmpty;
    final modelName = (deviceModel.isNotEmpty && deviceModel.toLowerCase() != 'unknown') ? deviceModel : null;

    if (isApp) {
      if (modelName != null) {
        return '$modelName ($osName $osVersion) – App'.replaceAll('  ', ' ').trim();
      }
      return '$osName $osVersion – App'.replaceAll('  ', ' ').trim();
    } else {
      final browserName = browser ?? 'Browser';
      return '$osName $osVersion ($browserName)'.replaceAll('  ', ' ').trim();
    }
  }

  /// Returns an appropriate icon name hint for the UI to pick an icon
  String get platformIconHint {
    switch (platform) {
      case 'android':
        return 'phone_android';
      case 'ios':
        return 'phone_iphone';
      case 'macos':
        return 'laptop_mac';
      case 'windows':
        return 'desktop_windows';
      case 'linux':
        return 'computer';
      case 'web':
        return 'language';
      default:
        return 'devices';
    }
  }

  factory DeviceSession.fromJson(Map<String, dynamic> json) {
    return DeviceSession(
      sessionId: json['sessionId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      loginMethod: json['loginMethod'] as String? ?? 'email',
      deviceModel: json['deviceModel'] as String? ?? 'Unknown',
      osName: json['osName'] as String? ?? 'Unknown',
      osVersion: json['osVersion'] as String? ?? '',
      platform: json['platform'] as String? ?? 'unknown',
      browser: json['browser'] as String?,
      appVersion: json['appVersion'] as String?,
      loginTime: json['loginTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['loginTime'] as num).toInt())
          : DateTime.now(),
      lastActive: json['lastActive'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['lastActive'] as num).toInt())
          : DateTime.now(),
      ipAddress: json['ipAddress'] as String?,
      location: json['location'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'userId': userId,
      'email': email,
      'loginMethod': loginMethod,
      'deviceModel': deviceModel,
      'osName': osName,
      'osVersion': osVersion,
      'platform': platform,
      'browser': browser,
      'appVersion': appVersion,
      'loginTime': loginTime.millisecondsSinceEpoch,
      'lastActive': lastActive.millisecondsSinceEpoch,
      'ipAddress': ipAddress,
      'location': location,
    };
  }

  DeviceSession copyWith({
    String? sessionId,
    String? userId,
    String? email,
    String? loginMethod,
    String? deviceModel,
    String? osName,
    String? osVersion,
    String? platform,
    String? browser,
    String? appVersion,
    DateTime? loginTime,
    DateTime? lastActive,
    String? ipAddress,
    String? location,
  }) {
    return DeviceSession(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      loginMethod: loginMethod ?? this.loginMethod,
      deviceModel: deviceModel ?? this.deviceModel,
      osName: osName ?? this.osName,
      osVersion: osVersion ?? this.osVersion,
      platform: platform ?? this.platform,
      browser: browser ?? this.browser,
      appVersion: appVersion ?? this.appVersion,
      loginTime: loginTime ?? this.loginTime,
      lastActive: lastActive ?? this.lastActive,
      ipAddress: ipAddress ?? this.ipAddress,
      location: location ?? this.location,
    );
  }
}
