import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/generated/l10n.dart';

/// Distinct from the `isVerified` checkmark.
/// Shows only when [isVerifiedSeller] == true.
class TrustedSellerBadge extends StatelessWidget {
  final bool isVerifiedSeller;
  final bool
      compact; // true = icon only (for tight spaces like profile image corner)

  const TrustedSellerBadge({
    super.key,
    required this.isVerifiedSeller,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVerifiedSeller) return const SizedBox.shrink();

    if (compact) {
      return Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          gradient: GradientsManager.mainGoldGradient(context),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child:
            Icon(Icons.verified_user_rounded, size: 12.sp, color: Colors.white),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        gradient: GradientsManager.mainGoldGradient(context),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user_rounded, size: 10.sp, color: Colors.white),
          SizedBox(width: 3.w),
          Text(
            S.of(context).trustedSeller,
            style: TextStyle(
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
