import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../helpers/DeepLinkConstants.dart';

class ShareService {
  static String _storeLink() => Platform.isIOS
      ? DeepLinkConstants.appStoreUrl
      : DeepLinkConstants.playStoreUrl;

  static Future<void> shareProfile({
    required BuildContext context,
    required String userId,
    required String userName,
    String profileDetails = '',
  }) async {
    try {
      final link = DeepLinkConstants.profileDeepLink(userId);
      final shareText =
          '''
$userName

${profileDetails.isNotEmpty ? '$profileDetails\n\n' : ''}${S.of(context).checkMyProfile}
$link''';

      await Share.share(
        shareText.trim(),
        subject: '$userName - ${S.of(context).damarotaProfile}',
      );
    } catch (e) {
      _showErrorSnackbar(context, e.toString());
    }
  }

  static Future<void> sharePost({
    required BuildContext context,
    required String postId,
    required String postTitle,
    String? postPrice,
    String category = '',
  }) async {
    try {
      final link = DeepLinkConstants.postDeepLink(postId);
      final priceText = postPrice != null ? '\n${postPrice}' : '';
      final categoryText = category.isNotEmpty ? '\n$category' : '';

      final shareText =
          '''
$postTitle$priceText$categoryText

${S.of(context).checkThisOffer}
$link''';

      await Share.share(shareText.trim(), subject: postTitle);
    } catch (e) {
      _showErrorSnackbar(context, e.toString());
    }
  }

  static Future<void> shareReel({
    required BuildContext context,
    required String reelId,
    required String reelTitle,
  }) async {
    try {
      final link = DeepLinkConstants.reelDeepLink(reelId);
      final shareText =
          '''
$reelTitle

${S.of(context).checkThisReel}
$link''';
      await Share.share(shareText.trim(), subject: reelTitle);
    } catch (e) {
      _showErrorSnackbar(context, e.toString());
    }
  }

  static Future<void> shareStory({
    required BuildContext context,
    required String storyId,
    required String storyTitle,
  }) async {
    try {
      final link = DeepLinkConstants.storyDeepLink(storyId);
      final shareText =
          '''
$storyTitle

${S.of(context).checkThisStory}
$link''';
      await Share.share(shareText.trim(), subject: storyTitle);
    } catch (e) {
      _showErrorSnackbar(context, e.toString());
    }
  }

  static void _showErrorSnackbar(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${S.of(context).errorSharing}: $error'),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red[600],
      ),
    );
  }
}
