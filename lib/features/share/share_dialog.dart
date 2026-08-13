import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/networking/api_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/gradientscolor.dart';
import '../../core/theming/styles.dart';
import '../../generated/l10n.dart';

class ShareDialog extends StatelessWidget {
  final String content;
  final bool isprofile;
  const ShareDialog({super.key, required this.content, this.isprofile = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            S.of(context).share,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildShareIcon(
                  'assets/images/whats_icon.png',
                  () => _shareAndClose(context, _shareViaWhatsApp),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/instagram_icon.png',
                  () => _shareAndClose(context, _shareViaInstagram),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/twitter.png',
                  () => _shareAndClose(context, _shareViaTwitter),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/linkedin_icon_black.png',
                  () => _shareAndClose(context, _shareViaLinkedIn),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/facebook_icon_black.png',
                  () => _shareAndClose(context, _shareViaFacebook),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/messenger_icon_black.png',
                  () => _shareAndClose(context, _shareViaMessenger),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/gmail_icon.png',
                  () => _shareAndClose(context, _shareViaGmail),
                  context,
                ),
                const SizedBox(width: 10),
                _buildShareIcon(
                  'assets/images/google-black-icon.webp',
                  () => _shareAndClose(context, _shareViaGoogle),
                  context,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // GO button — full-width gold gradient
          InkWell(
            onTap: () {
              _shareViaWhatsApp();
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 13.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  S.of(context).go,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    fontFamily: 'Jannah',
                    letterSpacing: .5,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
        ],
      ),
    );
  }

  void _shareAndClose(BuildContext context, Function shareMethod) {
    shareMethod();
    Navigator.pop(context);
  }

  Widget _buildShareIcon(
    String imagePath,
    VoidCallback onTap,
    BuildContext context,
  ) {
    return InkWell(
      onTap: onTap,
      child: Image.asset(
        imagePath,
        height: 40,
        width: 40,
        color: ColorsManager.deepGold(context),
      ),
    );
  }

  void _shareViaWhatsApp() {
    Share.share(content);
  }

  void _shareViaFacebook() async {
    final encodedContent = Uri.encodeComponent(content);
    final url = Uri.parse(
      'https://www.facebook.com/sharer/sharer.php?quote=$encodedContent',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Share.share(content);
    }
  }

  void _shareViaTwitter() async {
    final encodedContent = Uri.encodeComponent(content);
    final url = Uri.parse(
      'https://twitter.com/intent/tweet?text=$encodedContent',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Share.share(content);
    }
  }

  void _shareViaGmail() {
    Share.share(content, subject: 'Check out this on Damarota!');
  }

  void _shareViaInstagram() {
    Share.share(content);
  }

  void _shareViaLinkedIn() async {
    final encodedContent = Uri.encodeComponent(content);
    final url = Uri.parse(
      'https://www.linkedin.com/sharing/share-offsite/?url=$encodedContent',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Share.share(content);
    }
  }

  void _shareViaGoogle() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      queryParameters: {
        'subject': 'Check this out on Damarota!',
        'body': content,
      },
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Share.share(content);
    }
  }

  Future<void> _shareViaMessenger() async {
    final encodedContent = Uri.encodeComponent(content);
    final url = Uri.parse('fb-messenger://share?link=$encodedContent');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      Share.share(content);
    }
  }
}
