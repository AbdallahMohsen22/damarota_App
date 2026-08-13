import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/colors.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/colors.dart';
import '../theming/gradientscolor.dart';

class AppTextButton extends StatelessWidget {
  final double? borderRadius;
  final Color? backgroundColor;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? buttonWidth;
  final double? buttonHeight;
  final String buttonText;
  final TextStyle textStyle;
  final VoidCallback onPressed;
  final bool? isLoading;
  final Color? colorIndicator;

  const AppTextButton({
    super.key,
    this.borderRadius,
    this.backgroundColor,
    this.horizontalPadding,
    this.verticalPadding,
    this.buttonHeight,
    this.buttonWidth,
    this.isLoading,
    this.colorIndicator,
    required this.buttonText,
    required this.textStyle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // final gradient = isDark
    //     ? const LinearGradient(
    //   colors: [
    //     Color(0xFF6A522E), // بني ذهبي داكن
    //     Color(0xFFB89653), // ذهبي ناعم
    //     Color(0xFF6A522E),
    //   ],
    //   begin: Alignment.centerLeft,
    //   end: Alignment.centerRight,
    // )
    //     : const LinearGradient(
    //   colors: [
    //     Color(0xFFCEB89E), // بيج برونزي
    //     Color(0xFFEAD9C4), // بيج ذهبي ناعم
    //     Color(0xFFCEB89E),
    //   ],
    //   begin: Alignment.centerLeft,
    //   end: Alignment.centerRight,
    // );

    final gradient = GradientsManager.mainGoldGradient(context);

    final radius = BorderRadius.circular(borderRadius ?? 8.0);

    return Container(
      width: buttonWidth?.w ?? double.maxFinite,
      height: buttonHeight ?? 50.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: const [
            Color(0xFFD2B095),
            Color(0xFFB49076),
            Color(0xFFA67F62),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: radius,
      ),
      child: TextButton(
        style: ButtonStyle(
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(borderRadius: radius),
          ),
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
          padding: WidgetStateProperty.all<EdgeInsets>(
            EdgeInsets.symmetric(
              horizontal: horizontalPadding?.w ?? 12.w,
              vertical: verticalPadding?.h ?? 12.h,
            ),
          ),
          fixedSize: WidgetStateProperty.all(
            Size(buttonWidth?.w ?? double.maxFinite, buttonHeight ?? 50.h),
          ),
        ),
        onPressed: onPressed,
        child: isLoading == true
            ? Center(
                child: CupertinoActivityIndicator(
                  color: colorIndicator ?? Colors.white,
                ),
              )
            : Text(
                buttonText,
                style: textStyle,
              ),
      ),
    );
  }
}

// class AppTextButton extends StatelessWidget {
//   final double? borderRadius;
//   final Color? backgroundColor;
//   final double? horizontalPadding;
//   final double? verticalPadding;
//   final double? buttonWidth;
//   final double? buttonHeight;
//   final String buttonText;
//   final TextStyle textStyle;
//   final VoidCallback onPressed;
//   final bool? isLoading;
//   final Color? colorIndicator;
//   const AppTextButton({
//     super.key,
//     this.borderRadius,
//     this.backgroundColor,
//     this.horizontalPadding,
//     this.verticalPadding,
//     this.buttonHeight,
//     this.buttonWidth,
//     this.isLoading,
//     this.colorIndicator,
//     required this.buttonText,
//     required this.textStyle,
//     required this.onPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return TextButton(
//       style: ButtonStyle(
//         shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//           RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
//           ),
//         ),
//         backgroundColor: WidgetStatePropertyAll(
//           backgroundColor ?? ColorsManager.deepGold(context),
//         ),
//         padding: WidgetStateProperty.all<EdgeInsets>(
//           EdgeInsets.symmetric(
//             horizontal: horizontalPadding?.w ?? 12.w,
//             vertical: verticalPadding?.h ?? 14.h,
//           ),
//         ),
//         fixedSize: WidgetStateProperty.all(
//           Size(buttonWidth?.w ?? double.maxFinite, buttonHeight ?? 50.h),
//         ),
//       ),
//       onPressed: onPressed,
//       child: isLoading == true
//           ? Center(
//               child: CupertinoActivityIndicator(
//                 color: colorIndicator ?? ColorsManager.deepGold(context),
//               ),
//             )
//           : Text(
//               buttonText,
//               style: textStyle,
//             ),
//     );
//   }
// }
