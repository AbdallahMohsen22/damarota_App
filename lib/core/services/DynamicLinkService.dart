import 'dart:async';
import 'package:app_links/app_links.dart';

typedef DeepLinkCallback = void Function(String host, String id, String? extra);

/// Handles both:
///  - custom scheme links: damarota://post/537
///  - App Links / Universal Links: https://damarota012-001-site1.rtempurl.com/share/post/537
class DynamicLinkService {
  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _subscription;

  static Future<void> setupDynamicLinkListener(DeepLinkCallback onLink) async {
    // Cold start (app opened directly via a link)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) _handleUri(initialUri, onLink);
    } catch (e) {
      print('❌ Error reading initial deep link: $e');
    }

    // App already running in background/foreground
    _subscription = _appLinks.uriLinkStream.listen(
      (uri) => _handleUri(uri, onLink),
      onError: (err) => print('❌ Deep link stream error: $err'),
    );
  }

  static void _handleUri(Uri uri, DeepLinkCallback onLink) {
    print('📱 Incoming link: $uri');
    String host = '';
    String id = '';

    if (uri.scheme == 'damarota') {
      // damarota://post/537  -> host = "post", pathSegments = ["537"]
      host = uri.host;
      id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
    } else {
      // https://domain/share/post/537
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      final shareIndex = segments.indexOf('share');
      final relevant = shareIndex >= 0
          ? segments.sublist(shareIndex + 1)
          : segments;
      host = relevant.isNotEmpty ? relevant[0] : '';
      id = relevant.length > 1 ? relevant[1] : '';
    }

    final extra = uri.queryParameters['extra'];

    if (host.isNotEmpty && id.isNotEmpty) {
      onLink(host, id, extra);
    } else {
      print('⚠️ Could not parse host/id from link: $uri');
    }
  }

  static void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
