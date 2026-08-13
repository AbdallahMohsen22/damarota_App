import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../helpers/spacing.dart';
import '../theming/styles.dart';

class NoDataFoundScreen extends StatelessWidget {
  final String message;

  const NoDataFoundScreen({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            verticalSpace(20.h),
            Text(message, style: TextStyles.font16BlackBold(context)),
            verticalSpace(10.h),

          ],
        ),
      ),
    );
  }
}