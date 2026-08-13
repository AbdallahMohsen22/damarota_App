// import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
// import 'package:flutter/material.dart';
// import 'package:damarota_new/core/routing/routes.dart';

// import '../helpers/DeepLinkConstants.dart';

// class DeepLinkHandler {
//   static final FirebaseDynamicLinks _dynamicLinks =
//       FirebaseDynamicLinks.instance;

//   /// Initialize deep link listener
//   /// Call this in your main.dart or in the root widget's initState
//   static Future<void> initDynamicLinks({
//     required BuildContext context,
//     required Function(String route, Map<String, String> params) onRouteReceived,
//   }) async {
//     // Handle initial link when app is launched from cold state
//     try {
//       final PendingDynamicLinkData? initialLink =
//           await _dynamicLinks.getInitialLink();
//       if (initialLink != null) {
//         _handleDeepLink(initialLink.link, context, onRouteReceived);
//       }
//     } catch (e) {
//       print('Error getting initial link: $e');
//     }

//     // Listen for dynamic links when app is already running
//     _dynamicLinks.onLink.listen(
//       (PendingDynamicLinkData dynamicLinkData) {
//         _handleDeepLink(dynamicLinkData.link, context, onRouteReceived);
//       },
//       onError: (e) {
//         print('Dynamic Link failed: ${e.message}');
//       },
//     );
//   }

//   /// Handle deep link and navigate to appropriate route
//   static void _handleDeepLink(
//     Uri? deepLink,
//     BuildContext context,
//     Function(String route, Map<String, String> params) onRouteReceived,
//   ) {
//     if (deepLink == null) return;

//     final String path = deepLink.path;
//     final Map<String, String> params = {};

//     print('Deep Link: ${deepLink.toString()}');

//     try {
//       // Parse app scheme links (damarota://)
//       if (deepLink.scheme == 'damarota') {
//         final host = deepLink.host;
//         final segments = deepLink.pathSegments;

//         switch (host) {
//           case 'profile':
//             if (segments.isNotEmpty) {
//               final userId = segments[0];
//               params['userId'] = userId;
//               _navigateToProfile(context, userId);
//             }
//             break;

//           case 'post':
//             if (segments.isNotEmpty) {
//               final postId = segments[0];
//               params['postId'] = postId;
//               _navigateToPost(context, postId);
//             }
//             break;

//           case 'reel':
//             if (segments.isNotEmpty) {
//               final reelId = segments[0];
//               params['reelId'] = reelId;
//               _navigateToReel(context, reelId);
//             }
//             break;

//           case 'story':
//             if (segments.isNotEmpty) {
//               final storyId = segments[0];
//               params['storyId'] = storyId;
//               _navigateToStory(context, storyId);
//             }
//             break;

//           case 'category':
//             if (segments.isNotEmpty) {
//               final categoryName = segments[0];
//               params['category'] = categoryName;
//               _navigateToCategory(context, categoryName);
//             }
//             break;

//           case 'search':
//             final query = deepLink.queryParameters['q'] ?? '';
//             if (query.isNotEmpty) {
//               params['query'] = query;
//               _navigateToSearch(context, query);
//             }
//             break;
//         }

//         onRouteReceived('/${host}', params);
//       }
//       // Parse web URL links (https://damarota.com)
//       else if (deepLink.scheme == 'https' && deepLink.host == 'damarota.com') {
//         final pathSegments = deepLink.pathSegments;

//         if (pathSegments.contains('profile') && pathSegments.length > 1) {
//           final userId = pathSegments[pathSegments.indexOf('profile') + 1];
//           params['userId'] = userId;
//           _navigateToProfile(context, userId);
//         } else if (pathSegments.contains('post') && pathSegments.length > 1) {
//           final postId = pathSegments[pathSegments.indexOf('post') + 1];
//           params['postId'] = postId;
//           _navigateToPost(context, postId);
//         } else if (pathSegments.contains('reel') && pathSegments.length > 1) {
//           final reelId = pathSegments[pathSegments.indexOf('reel') + 1];
//           params['reelId'] = reelId;
//           _navigateToReel(context, reelId);
//         }
//       }
//     } catch (e) {
//       print('Error handling deep link: $e');
//     }
//   }

//   /// Navigate to user profile
//   static void _navigateToProfile(BuildContext context, String userId) {
//     // TODO: Implement navigation to profile screen with userId
//     print('Navigate to profile: $userId');
//     // Example:
//     // Navigator.of(context).pushNamed(
//     //   Routes.profileScreen,
//     //   arguments: userId,
//     // );
//   }

//   /// Navigate to post detail
//   static void _navigateToPost(BuildContext context, String postId) {
//     // TODO: Implement navigation to post detail screen
//     print('Navigate to post: $postId');
//     // Example:
//     // Navigator.of(context).pushNamed(
//     //   Routes.postDetail,
//     //   arguments: postId,
//     // );
//   }

//   /// Navigate to reel detail
//   static void _navigateToReel(BuildContext context, String reelId) {
//     // TODO: Implement navigation to reel screen
//     print('Navigate to reel: $reelId');
//   }

//   /// Navigate to story detail
//   static void _navigateToStory(BuildContext context, String storyId) {
//     // TODO: Implement navigation to story screen
//     print('Navigate to story: $storyId');
//   }

//   /// Navigate to category
//   static void _navigateToCategory(BuildContext context, String categoryName) {
//     // TODO: Implement navigation to category screen
//     print('Navigate to category: $categoryName');
//   }

//   /// Navigate to search results
//   static void _navigateToSearch(BuildContext context, String query) {
//     // TODO: Implement navigation to search screen
//     print('Navigate to search: $query');
//   }

//   /// Create dynamic link (Firebase Dynamic Links)
//   /// This is optional - only if you want Firebase Dynamic Links support
//   static Future<String> createProfileDynamicLink(String userId) async {
//     try {
//       final DynamicLinkParameters parameters = DynamicLinkParameters(
//         uriPrefix: 'https://damarota.page.link', // Your Firebase domain
//         link: Uri.parse('${DeepLinkConstants.appScheme}profile/$userId'),
//         androidParameters: const AndroidParameters(
//           packageName: 'com.elsaleh.damarota_new',
//           minimumVersion: 1,
//         ),
//         iosParameters: const IOSParameters(
//           bundleId: 'com.elsaleh.damarota_new',
//           minimumVersion: '1.0',
//         ),
//       );

//       final ShortDynamicLink shortLink =
//           await _dynamicLinks.buildShortLink(parameters);
//       return shortLink.shortUrl.toString();
//     } catch (e) {
//       print('Error creating dynamic link: $e');
//       return DeepLinkConstants.profileDeepLink(userId);
//     }
//   }

//   /// Create dynamic link for post
//   static Future<String> createPostDynamicLink(String postId) async {
//     try {
//       final DynamicLinkParameters parameters = DynamicLinkParameters(
//         uriPrefix: 'https://damarota.page.link',
//         link: Uri.parse('${DeepLinkConstants.appScheme}post/$postId'),
//         androidParameters: const AndroidParameters(
//           packageName: 'com.elsaleh.damarota_new',
//           minimumVersion: 1,
//         ),
//         iosParameters: const IOSParameters(
//           bundleId: 'com.elsaleh.damarota_new',
//           minimumVersion: '1.0',
//         ),
//       );

//       final ShortDynamicLink shortLink =
//           await _dynamicLinks.buildShortLink(parameters);
//       return shortLink.shortUrl.toString();
//     } catch (e) {
//       print('Error creating dynamic link: $e');
//       return DeepLinkConstants.postDeepLink(postId);
//     }
//   }
// }

import 'package:flutter/material.dart';
import '../helpers/DeepLinkConstants.dart';

/// Legacy helper — prefer DynamicLinkService (wired in main.dart) for new code.
class DeepLinkHandler {
  static void handleUri(
    Uri deepLink,
    BuildContext context,
    Function(String route, Map<String, String> params) onRouteReceived,
  ) {
    final Map<String, String> params = {};
    try {
      String host = '';
      String id = '';

      if (deepLink.scheme == 'damarota') {
        host = deepLink.host;
        id = deepLink.pathSegments.isNotEmpty
            ? deepLink.pathSegments.first
            : '';
      } else if (deepLink.scheme == 'https') {
        final segments = deepLink.pathSegments
            .where((s) => s.isNotEmpty)
            .toList();
        final shareIndex = segments.indexOf('share');
        final relevant = shareIndex >= 0
            ? segments.sublist(shareIndex + 1)
            : segments;
        host = relevant.isNotEmpty ? relevant[0] : '';
        id = relevant.length > 1 ? relevant[1] : '';
      }

      if (host.isNotEmpty && id.isNotEmpty) {
        params[host == 'profile' ? 'userId' : '${host}Id'] = id;
        onRouteReceived('/$host', params);
      }
    } catch (e) {
      print('Error handling deep link: $e');
    }
  }
}
