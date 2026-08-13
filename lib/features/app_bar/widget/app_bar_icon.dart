import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';

Widget appBarIcon({required String image, required Function() onTap}) {
  return  Row(
    children: [
      InkWell(
        onTap: onTap,
        child: Image.asset(
          image,
          height: 30.h,
          width: 30.w,
        ),
      ),
      horizontalSpace(2),
    ],
  );
}