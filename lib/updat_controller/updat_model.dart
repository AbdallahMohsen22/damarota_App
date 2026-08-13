class AppUpdateController {
  final String googlPlayLink =
      'https://play.google.com/store/apps/details?id=com.elsaleh.damarota_new';
  final String version;
  final String appleStoreLink =
      'https://apps.apple.com/us/app/damarota-%D8%AF%D8%A7%D9%85%D8%A7%D8%B1%D9%88%D8%AA%D8%A7/id6757470298';

  AppUpdateController({required this.version});

  factory AppUpdateController.fromJson(Map<String, dynamic> json) {
    // Handle version as string (e.g., "1.0.0") or int
    String versionNumber;
    if (json['version'] is String) {
      // Extract first character from version string (e.g., "1.0.0" -> "1" -> 1)
      String versionString = json['version'] as String;
      versionNumber = versionString;
    } else {
      versionNumber = json['version'] as String;
    }

    return AppUpdateController(version: versionNumber);
  }

  Map<String, dynamic> toJson() {
    return {'version': version};
  }
}
