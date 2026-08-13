import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/DeepLinkConstants.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/theming/gradientscolor.dart';

class CopyLinkWidget extends StatefulWidget {
  final int postId;
  const CopyLinkWidget({Key? key, required this.postId}) : super(key: key);

  @override
  State<CopyLinkWidget> createState() => _CopyLinkWidgetState();
}

class _CopyLinkWidgetState extends State<CopyLinkWidget> {
  bool _copied = false;

  Future<void> increaseCopyCount(int postId, String userId) async {
    print('📢 increaseCopyCount called for postId: $postId');
    try {
      final response = await Dio().post(
        '${ApiConstants.apiBaseUrl}Posts/IncreaseCopyCount/$postId/$userId',
      );

      if (response.statusCode == 200) {
        print('✅ Copy count increased');
      } else {
        print('⚠️ Failed to increase copy count: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error while increasing copy count: $e');
    }
  }

  Future<void> _copyLink() async {
    final String link = DeepLinkConstants.postDeepLink(
      widget.postId.toString(),
    );
    await Clipboard.setData(ClipboardData(text: link));
    await increaseCopyCount(widget.postId, uId!);

    setState(() {
      _copied = true;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Link copied to clipboard'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Icon ──────────────────────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              _copied ? Icons.check_circle_outline : Icons.link,
              key: ValueKey(_copied),
              size: 56.sp,
              color: _copied ? Colors.green : ColorsManager.deepGold(context),
            ),
          ),
          SizedBox(height: 18.h),

          // ── Title ─────────────────────────────────────
          Text(
            _copied ? 'Link copied!' : 'Copy post link',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),

          // ── Subtitle ──────────────────────────────────
          Text(
            _copied
                ? 'Share this post with anyone'
                : 'Tap the button to copy link',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorsManager.secondaryText(context),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 22.h),

          // ── Button ────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: _copied
                    ? LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade600],
                      )
                    : GradientsManager.mainGoldGradient(context),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: ElevatedButton.icon(
                onPressed: _copied ? null : _copyLink,
                icon: Icon(
                  _copied ? Icons.check : Icons.copy,
                  size: 20.sp,
                  color: _copied ? Colors.white : Colors.black,
                ),
                label: Text(
                  _copied ? 'Copied' : 'Copy Link',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: _copied ? Colors.white : Colors.black,
                    letterSpacing: 0.5.sp,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
