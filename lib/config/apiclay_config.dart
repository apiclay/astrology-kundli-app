/// Public ApiClay Client App configuration.
///
/// SECURITY: Only public ApiClay Client App IDs (`app_...`) belong in a mobile
/// or web app. Never place a private ApiClay API key (`apiclay_...`) in client
/// source code. Pass IDs at build time via `--dart-define-from-file=dart_defines.json`
/// or enter them inside the app's Settings dialog.
class ApiClayConfig {
  const ApiClayConfig({
    this.iosAppId = '',
    this.androidAppId = '',
    this.webAppId = '',
  });

  final String iosAppId;
  final String androidAppId;
  final String webAppId;

  static const String _envIos = String.fromEnvironment('APICLAY_IOS_APP_ID');
  static const String _envAndroid =
      String.fromEnvironment('APICLAY_ANDROID_APP_ID');
  static const String _envWeb = String.fromEnvironment('APICLAY_WEB_APP_ID');

  factory ApiClayConfig.fromEnvironment() {
    return const ApiClayConfig(
      iosAppId: _envIos,
      androidAppId: _envAndroid,
      webAppId: _envWeb,
    );
  }

  bool get hasAnyAppId =>
      iosAppId.trim().isNotEmpty ||
      androidAppId.trim().isNotEmpty ||
      webAppId.trim().isNotEmpty;

  ApiClayConfig copyWith({
    String? iosAppId,
    String? androidAppId,
    String? webAppId,
  }) {
    return ApiClayConfig(
      iosAppId: iosAppId ?? this.iosAppId,
      androidAppId: androidAppId ?? this.androidAppId,
      webAppId: webAppId ?? this.webAppId,
    );
  }

  Map<String, dynamic> toJson() => {
        'iosAppId': iosAppId,
        'androidAppId': androidAppId,
        'webAppId': webAppId,
      };

  factory ApiClayConfig.fromJson(Map<String, dynamic> json) {
    return ApiClayConfig(
      iosAppId: (json['iosAppId'] as String? ?? '').trim(),
      androidAppId: (json['androidAppId'] as String? ?? '').trim(),
      webAppId: (json['webAppId'] as String? ?? '').trim(),
    );
  }
}
