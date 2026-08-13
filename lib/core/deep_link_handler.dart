import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen copy.dart';
import 'shared_constants.dart';

class DeepLinkHandler {
  static final DeepLinkHandler _instance = DeepLinkHandler._();
  factory DeepLinkHandler() => _instance;
  DeepLinkHandler._();

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  GlobalKey<NavigatorState>? _navigatorKey;

  void init(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    _appLinks = AppLinks();

    // Handle link when app is opened from terminated state
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleDeepLink(uri);
    });

    // Handle links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  void dispose() {
    _linkSubscription?.cancel();
  }

  void _handleDeepLink(Uri uri) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return;

    // URL formats:
    // https://damarota012-001-site1.rtempurl.com/share/post/380
    // https://damarota012-001-site1.rtempurl.com/share/story/123
    // damarota://post/380
    // damarota://story/123

    String? type;
    String? id;

    if (uri.scheme == 'damarota') {
      // Custom scheme: damarota://post/380
      type = uri.host; // "post" or "story"
      id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    } else if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'share') {
      // Web URL: /share/post/380
      if (uri.pathSegments.length >= 3) {
        type = uri.pathSegments[1]; // "post" or "story"
        id = uri.pathSegments[2];
      }
    }

    if (type == null || id == null) return;

    final parsedId = int.tryParse(id);
    if (parsedId == null) return;

    switch (type) {
      case 'post':
        navigator.push(
          MaterialPageRoute(
            builder: (_) => PreviewPostScreenCopy(
              postId: parsedId,
              userId: uId,
            ),
          ),
        );
        break;
      // Add more types here later (story, plate, etc.)
    }
  }

  /// Generates a shareable deep link URL for a post
  static String postShareLink(int postId) {
    return 'https://damarota012-001-site1.rtempurl.com/share/post/$postId';
  }

  /// Generates a shareable deep link URL for a story/trend
  static String storyShareLink(dynamic storyId) {
    return 'https://damarota012-001-site1.rtempurl.com/share/story/$storyId';
  }
}
