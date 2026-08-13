import 'package:damarota_new/features/home/widgets/showgeneral_dialog.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';

void approvedDialog(BuildContext context) {
  showBottomDialog(
    context: context,
    child: _ApprovedSheetContent(),
  );
}

class _ApprovedSheetContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12, blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        children: [
          // ── Drag handle ──────────────────────────────────────
          Container(
            width: 40,
            height: 4,
            margin: EdgeInsets.only(top: 12.h, bottom: 14.h),
            decoration: BoxDecoration(
              color: ColorsManager.sofltGoldGrey2(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // ── Title ────────────────────────────────────────────
          Text(
            S.of(context).approved,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontFamily: 'Jannah',
              letterSpacing: -.3,
            ),
          ),

          SizedBox(height: 6.h),

          // ── Thin gold divider ─────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),

          SizedBox(height: 10.h),

          // ── List ─────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 20.h),
              children: [
                ApprovedDialogWidgetItem(
                  title: 'استثمر في دبي',
                  description: 'Invest In Dubai',
                  iconAssetPath: 'assets/images/dubai_invest.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'دبي الرقمية',
                  description: 'Digital Dubai',
                  iconAssetPath: 'assets/images/digital_dubai.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'حكومة دبي',
                  description: 'Government Of Dubai',
                  iconAssetPath: 'assets/images/dubai_gov.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'دائرة التنمية الاقتصادية',
                  description: 'Dubai Of Economic',
                  iconAssetPath: 'assets/images/dubai_eco.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'دبي للاقتصاد والسياحة',
                  description: 'Dubai Economy And Tourism',
                  iconAssetPath: 'assets/images/ecoandtur.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'غرفة دبي',
                  description: 'Dubai Chamber',
                  iconAssetPath: 'assets/images/dubai_chamber.png',
                  onPressed: () {},
                ),
                ApprovedDialogWidgetItem(
                  title: 'وزارة الاقتصاد',
                  description: 'Ministry Of Economy',
                  iconAssetPath: 'assets/images/ministry_of_economy.png',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ApprovedDialogWidgetItem extends StatelessWidget {
  final String title;
  final String description;
  final String iconAssetPath;
  final VoidCallback? onPressed;
  final bool? isLoading;

  const ApprovedDialogWidgetItem({
    Key? key,
    required this.title,
    required this.description,
    required this.iconAssetPath,
    required this.onPressed,
    this.isLoading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 9.h),
        padding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 14.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDisabled
                ? ColorsManager.lightGray(context).withOpacity(0.3)
                : ColorsManager.softGold(context).withOpacity(0.55),
            width: 1,
          ),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Icon circle
            isLoading == true
                ? CupertinoActivityIndicator(color: const Color(0xFFA67F62))
                : Container(
                    height: 42.h,
                    width: 42.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isDisabled
                          ? null
                          : const LinearGradient(
                              colors: [
                                Color(0xFFD2B095),
                                Color(0xFFB49076),
                                Color(0xFFA67F62),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      color: isDisabled ? Colors.grey.shade200 : null,
                    ),
                    child: iconAssetPath.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(9.0),
                            child: Image.asset(
                              iconAssetPath,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Icon(
                            Icons.check_circle_outline,
                            color: Colors.black,
                            size: 20.sp,
                          ),
                  ),

            SizedBox(width: 14.w),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: isDisabled
                          ? Colors.grey.shade500
                          : Theme.of(context).textTheme.bodyLarge?.color,
                      fontFamily: 'Jannah',
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: isDisabled
                          ? Colors.grey.shade400
                          : ColorsManager.secondaryText(context),
                    ),
                  ),
                ],
              ),
            ),

            if (!isDisabled)
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: const Color(0xFFB49076),
                size: 16.sp,
              ),
          ],
        ),
      ),
    );
  }
}
