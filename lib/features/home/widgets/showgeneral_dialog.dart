import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

void showBottomDialog({
  required BuildContext context,
  required Widget child,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, anim1, anim2) => Center(
      child: Material(
        color: Colors.transparent,
        elevation: 4,
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.8,
          height: MediaQuery.of(ctx).size.height * 0.5,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [
                Color(0x80D2B095), // تم تحويل FF إلى 80 ليعطي شفافية 50%
                Color(0x80B49076), // تم تحويل FF إلى 80 ليعطي شفافية 50%
                Color(0x80A67F62), // تم تحويل FF إلى 80 ليعطي شفافية 50%
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: child,
        ),
      ),
    ),
    transitionBuilder: (ctx, anim1, anim2, child) {
      return ScaleTransition(
        scale: Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).animate(anim1),
        child: FadeTransition(
          opacity: anim1,
          child: child,
        ),
      );
    },
  );
}
