// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// /// Reusable currency icon that replaces the old text-based AED/USD labels
// /// (S.of(context).aed / S.of(context).usd) with the aed.png / usd.png
// /// images.
// ///
// /// IMPORTANT: always pass either [color] or [gradient] — never call this
// /// with neither, or the icon falls back to the asset's raw black pixels,
// /// which is invisible/wrong in dark mode.
// ///
// /// - Pass [color] to tint the icon a flat color — used for the muted/plain
// ///   rows (matches `labelColor`, i.e. black in light mode / white70 in dark
// ///   mode), exactly like the old text label used to be.
// /// - Pass [gradient] to paint the icon with the same gold gradient used on
// ///   the price digits (`ColorsManager.mainGoldGradient`), so the icon
// ///   matches whenever it sits next to a gold price or an "Ask us" prompt.
// class CurrencyIcon extends StatelessWidget {
//   const CurrencyIcon({
//     required this.type,
//     this.color,
//     this.gradient,
//     super.key,
//   });

//   /// 'aed' or 'usd'
//   final String type;
//   final Color? color;
//   final Gradient? gradient;

//   @override
//   Widget build(BuildContext context) {
//     final image = Column(
//       children: [
//         Image.asset(
//           'assets/images/$type.png',
//           width: 14.w,
//           height: 14.h,

//           fit: BoxFit.fill,

//           color: gradient == null ? color : null,
//         ),
//         verticalSpace(2.h),
//       ],
//     );

//     if (gradient == null) return image;

//     return ShaderMask(
//       blendMode: BlendMode.srcIn,
//       shaderCallback: (bounds) => gradient!.createShader(
//         Rect.fromLTWH(0, 0, bounds.width, bounds.height),
//       ),
//       child: image,
//     );
//   }
// }

// currency_icon.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

/// Text-based currency label — بيستبدل صور aed.png / usd.png القديمة.
/// النص جاي من en.arb/ar.arb (aed/usd) عشان يدعم اللغتين.
class CurrencyIcon extends StatelessWidget {
  const CurrencyIcon({
    required this.type,
    this.color,
    this.gradient,
    this.fontSize,
    super.key,
  });

  final String type; // 'aed' or 'usd'
  final Color? color;
  final Gradient? gradient;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final label = type == 'aed' ? S.of(context).aed : S.of(context).usd;

    final text = Text(
      label,
      style: TextStyle(
        fontSize: fontSize ?? 14.sp,
        fontWeight: FontWeight.w700,
        height: 1.0, // 👈 يلغي الارتفاع الافتراضي للسطر عشان تتوسط بالضبط
        textBaseline: TextBaseline.alphabetic,
        color: gradient == null
            ? (color ?? Theme.of(context).textTheme.bodyLarge?.color)
            : null,
      ),
    );

    if (gradient == null) return text;

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient!.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: text,
    );
  }
}
