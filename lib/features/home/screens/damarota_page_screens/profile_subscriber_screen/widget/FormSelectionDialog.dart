import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

class FormSelectionDialog extends StatelessWidget {
  final String formType; // 'post', 'flash', 'trend', 'turbo'
  final VoidCallback onDamarotaFormSelected;

  const FormSelectionDialog({
    Key? key,
    required this.formType,
    required this.onDamarotaFormSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with close button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.of(context).selectFormType,
                  style: TextStyles.font14BlackBold(context),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
              ],
            ),

            verticalSpace(20),

            // ✅ Damarota Form Option (Enabled)
            _buildFormOption(
              context,
              title: S.of(context).damarotaForm,
              description: S.of(context).useStandardForm,
              isEnabled: true,
              onTap: onDamarotaFormSelected, // ✅ استدعاء الـ callback مباشرة
            ),

            verticalSpace(12),

            // ✅ AI Form Option (Disabled - Coming Soon)
            _buildFormOption(
              context,
              title: S.of(context).aiForm,
              description: S.of(context).soon,
              isEnabled: false,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(S.of(context).featureComingSoon),
                    duration: const Duration(seconds: 2),
                    backgroundColor: Colors.grey,
                  ),
                );
              },
            ),

            verticalSpace(16),
          ],
        ),
      ),
    );
  }

  Widget _buildFormOption(
    BuildContext context, {
    required String title,
    required String description,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: isEnabled
                ? ColorsManager.deepGold(context).withOpacity(0.3)
                : ColorsManager.gray(context).withOpacity(0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isEnabled
              ? ColorsManager.deepGold(context).withOpacity(0.05)
              : Colors.grey.withOpacity(0.05),
        ),
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.h,
              decoration: BoxDecoration(
                color: isEnabled
                    ? ColorsManager.deepGold(context).withOpacity(0.15)
                    : Colors.grey.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isEnabled ? Icons.check_circle : Icons.lock_clock,
                color: isEnabled
                    ? ColorsManager.deepGold(context)
                    : Colors.grey[400],
                size: 28,
              ),
            ),
            horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyles.font13BlackBold(context).copyWith(
                      color: isEnabled
                          ? ColorsManager.primaryText(context)
                          : Colors.grey[600],
                    ),
                  ),
                  verticalSpace(4),
                  Text(
                    description,
                    style: TextStyles.font10GrayRegular(context).copyWith(
                      color: isEnabled
                          ? ColorsManager.gray(context)
                          : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            if (isEnabled)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: ColorsManager.deepGold(context),
              )
            else
              Chip(
                label: Text(
                  S.of(context).soon,
                  style: TextStyles.font8BlackRegular(context).copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                backgroundColor: Colors.grey.withOpacity(0.2),
                side: BorderSide(color: Colors.grey.withOpacity(0.3)),
              ),
          ],
        ),
      ),
    );
  }
}
