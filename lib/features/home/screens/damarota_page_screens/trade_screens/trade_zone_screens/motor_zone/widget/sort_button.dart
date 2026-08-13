import 'package:damarota_new/core/helpers/custome_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../../../../../../../../core/theming/colors.dart';

class SortButton extends StatelessWidget {
  const SortButton({
    super.key,
    required this.fun,
    required this.lowToHigh,
    required this.isLoading,
    required this.isSelected,
    this.lowLabel,
    this.highLabel,
  });

  final bool lowToHigh;
  final bool isLoading;
  final bool isSelected;
  final Function fun;
  final String? lowLabel;
  final String? highLabel;

  @override
  Widget build(BuildContext context) {
    final label = lowToHigh
        ? (highLabel ?? S.of(context).lowToHigh)
        : (lowLabel ?? S.of(context).highToLow);
    return isLoading
        ? const Loader()
        : InkWell(
            onTap: () {
              fun();
            },
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? ColorsManager.deepGold(context)
                    : ColorsManager.gray(context).withOpacity(0.8),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
            ),
          );
  }
}
