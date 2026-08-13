class DeepLinkConstants {
  DeepLinkConstants._();

  // Your verified App Links / Universal Links domain (already in AndroidManifest.xml)
  static const String _webBaseUrl = 'https://damarota-b0238.web.app/share';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.elsaleh.damarota_new';

  static const String appStoreUrl =
      'https://apps.apple.com/us/app/damarota-%D8%AF%D8%A7%D9%85%D8%A7%D8%B1%D9%88%D8%AA%D8%A9/id6757470298';

  /// Shareable link — works whether or not the recipient has the app.
  static String profileDeepLink(String userId) =>
      '$_webBaseUrl/profile/$userId';
  static String postDeepLink(String postId) => '$_webBaseUrl/post/$postId';
  static String reelDeepLink(String reelId) => '$_webBaseUrl/reel/$reelId';
  static String storyDeepLink(String storyId) => '$_webBaseUrl/story/$storyId';

  /// Raw custom-scheme link — used only internally (e.g. by the landing page
  /// itself to try to open the app). Do NOT put this in shared text; it does
  /// nothing if the app isn't installed.
  static String profileAppScheme(String userId) => 'damarota://profile/$userId';
  static String postAppScheme(String postId) => 'damarota://post/$postId';
  static String reelAppScheme(String reelId) => 'damarota://reel/$reelId';
  static String storyAppScheme(String storyId) => 'damarota://story/$storyId';
}
