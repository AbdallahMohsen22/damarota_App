import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/networking/api_constants.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/helpers/DeepLinkConstants.dart';
import '../../../generated/l10n.dart';

class CopyLinkWidget extends StatefulWidget {
  final int postId;
  final String postTitle;
  final String? postPrice;

  const CopyLinkWidget({
    Key? key,
    required this.postId,
    required this.postTitle,
    this.postPrice,
  }) : super(key: key);

  @override
  State<CopyLinkWidget> createState() => _CopyLinkWidgetState();
}

class _CopyLinkWidgetState extends State<CopyLinkWidget> {
  bool _copied = false;
  bool _isLoading = false;

  Future<void> increaseCopyCount(int postId, String userId) async {
    try {
      final response = await Dio().post(
        '${ApiConstants.apiBaseUrl}Posts/IncreaseCopyCount/$postId/$userId',
      );
      if (response.statusCode != 200) {
        print('⚠️ Failed to increase copy count: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error while increasing copy count: $e');
    }
  }

  Future<void> _copyLink() async {
    setState(() => _isLoading = true);

    try {
      final link = DeepLinkConstants.postDeepLink(widget.postId.toString());

      await Clipboard.setData(ClipboardData(text: link));
      await increaseCopyCount(widget.postId, uId!);

      setState(() {
        _copied = true;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).copyLinkSnackbarSuccess),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green.shade600,
          ),
        );
      }

      await Future.delayed(const Duration(seconds: 3));
      if (mounted) setState(() => _copied = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).errorWithMessage(e.toString())),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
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
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isLoading
                ? CircularProgressIndicator(
                    key: const ValueKey('loading'),
                    valueColor: AlwaysStoppedAnimation(
                      ColorsManager.deepGold(context),
                    ),
                  )
                : Icon(
                    _copied ? Icons.check_circle_outline : Icons.link,
                    key: ValueKey(_copied),
                    size: 56.sp,
                    color: _copied
                        ? Colors.green
                        : ColorsManager.deepGold(context),
                  ),
          ),
          SizedBox(height: 18.h),

          Text(
            _copied
                ? S.of(context).copyLinkTitleCopied
                : _isLoading
                ? S.of(context).copyLinkTitleGenerating
                : S.of(context).copyLinkTitleDefault,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),

          Text(
            _copied
                ? S.of(context).copyLinkSubtitleCopied
                : _isLoading
                ? S.of(context).copyLinkSubtitleGenerating
                : S.of(context).copyLinkSubtitleDefault,
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorsManager.secondaryText(context),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 22.h),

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
                onPressed: _isLoading || _copied ? null : _copyLink,
                icon: Icon(
                  _copied ? Icons.check : Icons.copy,
                  size: 20.sp,
                  color: _copied ? Colors.white : Colors.black,
                ),
                label: Text(
                  _copied
                      ? S.of(context).copyLinkButtonCopied
                      : S.of(context).copyLinkButtonDefault,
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

          SizedBox(height: 16.h),
          Text(
            S.of(context).copyLinkInfoText,
            style: TextStyle(
              fontSize: 10.sp,
              color: ColorsManager.gray(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
