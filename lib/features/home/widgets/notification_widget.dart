import 'package:damarota_new/core/widgets/reusableborderedimage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../screens/main_screens_of_nav_bar/model/Notification_model.dart';

class NotificationWidget extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationWidget({
    super.key,
    required this.notification,
    required this.onTap,
  });

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _verticalGradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ✅ Use localized "Unknown" when sender name is null/empty
    final displayTitle = notification.title.trim().isNotEmpty
        ? notification.title
        : S.of(context).unknownSender;

    final Color cardBg = isRead
        ? Theme.of(context).cardColor
        : (isDark
            ? const Color(0xFFD2B095).withOpacity(0.08)
            : const Color(0xFFD2B095).withOpacity(0.10));

    final Color borderColor = isRead
        ? ColorsManager.lightGray(context).withOpacity(0.35)
        : const Color(0xFFD2B095).withOpacity(0.55);

    final Color titleColor = Theme.of(context).textTheme.bodyLarge!.color!;
    final Color bodyColor = ColorsManager.secondaryText(context);
    final Color timeColor = ColorsManager.gray(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isRead ? 0.03 : 0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Left accent bar (unread only) ──────────────
                if (!isRead)
                  Container(
                    width: 3,
                    decoration: const BoxDecoration(
                      gradient: _verticalGradient,
                    ),
                  ),

                // ── Card content ───────────────────────────────
                Expanded(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ReusableBorderedImage(
                          imageUrl: notification.imageUrl,
                          size: 36,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✅ Uses localized fallback
                              Text(
                                displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: titleColor,
                                  fontFamily: 'Jannah',
                                ),
                              ),
                              SizedBox(height: 2.h),

                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(
                                  notification.body,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    color: bodyColor,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              SizedBox(height: 3.h),

                              Text(
                                DateFormat('MMM dd · hh:mm a')
                                    .format(notification.timestamp),
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: timeColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6.w),
                        if (notification.actionType == 'new_post' ||
                            notification.actionType == 'new_turbo')
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 13.sp,
                            color: const Color(0xFFB49076),
                          )
                        else if (!isRead)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: _gradient,
                            ),
                          ),
                      ],
                    ),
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
