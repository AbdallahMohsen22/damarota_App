import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/theming/app_theme.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../share/sharedcolor.dart';

class TapletMainGrid extends StatelessWidget {
  final int index;
  final String title;
  final String count;
  final String icons;
  final String screens;
  final VoidCallback? onTap;

  const TapletMainGrid({
    super.key,
    required this.index,
    required this.count,
    required this.title,
    required this.icons,
    required this.screens,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(100),
      autofocus: false,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                blurRadius: 4,
                spreadRadius: 0.5,
                color: Colors.black.withValues(alpha: 0.35),
                offset: const Offset(2, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(7),
            gradient: GradientsManager.mainGoldGradient(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                CachedNetworkImage(
                  height: 40.h,
                  width: 40.w,
                  imageUrl: "${ApiConstants.imageApi}$icons",
                  placeholder: (context, url) =>
                      SizedBox(width: 40.w, height: 40.h), // ← no spinner
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
                horizontalSpace(12.w),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    // fontFamily: 'TradeGothic',
                  ),
                ),
                const SizedBox(width: 5.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
