import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/rotating_wheel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/theming/app_theme.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../share/sharedcolor.dart';

class MainGridItems extends StatelessWidget {
  final int index;
  final String title;
  final String count;
  final String icons;
  final String screens;
  final VoidCallback? onTap;

  const MainGridItems({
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

    final Color iconColor = isDark ? AppTheme.bgDark : AppTheme.bgOffWhite;

    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(100),
      autofocus: false,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        alignment: AlignmentDirectional.center,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              spreadRadius: 0.5,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.35),
              offset: const Offset(2, 2),
            ),
          ],
          borderRadius: BorderRadius.circular(7),
          gradient: LinearGradient(
            colors: isDark
                ? const [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ]
                : const [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ColorFiltered(
                colorFilter: ColorFilter.mode(iconColor, BlendMode.dstIn),
                child: CachedNetworkImage(
                  height: 28,
                  width: 28,
                  imageUrl: "${ApiConstants.imageApi}$icons",
                  placeholder: (context, url) =>
                      const SizedBox(width: 28, height: 28), // ← no spinner
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
              const SizedBox(width: 10.0),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.0,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                count,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 5.0),
            ],
          ),
        ),
      ),
    );
  }
}

class MainGridItemsIOS extends StatelessWidget {
  final int index;
  final String title;
  final String count;
  final String icons;
  final String screens;
  final VoidCallback? onTap;

  const MainGridItemsIOS({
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

    final Color iconColor = isDark ? AppTheme.bgDark : AppTheme.bgOffWhite;

    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(100),
      autofocus: false,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Container(
          alignment: AlignmentDirectional.center,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                blurRadius: 4,
                spreadRadius: 0.5,
                color: Colors.black.withOpacity(0.35),
                offset: const Offset(2, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(7),
            gradient: LinearGradient(
              colors: isDark
                  ? const [
                      Color(0xFFD2B095),
                      Color(0xFFB49076),
                      Color(0xFFA67F62),
                    ]
                  : const [
                      Color(0xFFD2B095),
                      Color(0xFFB49076),
                      Color(0xFFA67F62),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ColorFiltered(
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.dstIn),
                  child: CachedNetworkImage(
                    height: 80.h,
                    width: 80.w,
                    imageUrl: "${ApiConstants.imageApi}$icons",
                    placeholder: (context, url) =>
                        SizedBox(height: 80.h, width: 80.w),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
                const SizedBox(height: 15.0),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
