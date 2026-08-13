// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theming/styles.dart';

class TaxTile extends StatelessWidget {
  TaxTile({required this.string, super.key});
  String string;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 4.w),
        Image.asset(
          'assets/images/highligt.png',
          height: 9.h,
          width: 9.w,
          // ✅ FIX: Already theme-aware, kept as is
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey.shade500
              : Colors.grey.shade600,
        ),
        SizedBox(width: 2.w),
        Text(
          string,
          style: TextStyles.pfontsectionfuel(context),
        ),
      ],
    );
  }
}
