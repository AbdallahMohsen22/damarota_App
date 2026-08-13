// lib/core/widgets/subscription_tier_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/generated/l10n.dart';

class SubscriptionTierTile extends StatelessWidget {
  final String? tier; // "Free" | "Bronze" | "Silver" | "Gold"
  final VoidCallback onTap;

  const SubscriptionTierTile({
    super.key,
    required this.tier,
    required this.onTap,
  });

  IconData _tierIcon(String t) {
    switch (t.toLowerCase()) {
      case 'gold':
        return Icons.workspace_premium_rounded;
      case 'silver':
        return Icons.military_tech_rounded;
      case 'bronze':
        return Icons.shield_rounded;
      default: // Free
        return Icons.card_membership_rounded;
    }
  }

  String _tierLabel(BuildContext context, String t) {
    switch (t.toLowerCase()) {
      case 'gold':
        return S.of(context).tierGold;
      case 'silver':
        return S.of(context).tierSilver;
      case 'bronze':
        return S.of(context).tierBronze;
      default:
        return S.of(context).tierFree;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tierValue = tier ?? 'Free';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: ColorsManager.softGold(context).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: ColorsManager.softGold(context).withOpacity(0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                gradient: GradientsManager.mainGoldGradient(context),
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Icon(
                _tierIcon(tierValue),
                size: 15.sp,
                color: Colors.black,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                S.of(context).subscriptionPlan,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                gradient: GradientsManager.mainGoldGradient(context),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                _tierLabel(context, tierValue),
                style: TextStyle(
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 11.sp, color: ColorsManager.secondaryText(context)),
          ],
        ),
      ),
    );
  }
}
