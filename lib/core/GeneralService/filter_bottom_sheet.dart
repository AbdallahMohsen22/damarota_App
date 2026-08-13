import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../helpers/spacing.dart';
import '../theming/colors.dart';
import '../theming/styles.dart';
import '../widgets/app_text_booton.dart';

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Filters",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Divider(color: Colors.grey.shade400),
            // يمكنك هنا إضافة خيارات الفلاترة
            ListTile(
              title: const Text("All Conditions"),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context); // ← إغلاق الـ BottomSheet
                // ← قم بتنفيذ الفلاترة حسب الحاجة
              },
            ),
            ListTile(
              title: const Text("New Only"),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context);
                // ← الفلاترة بناءً على New
              },
            ),
            ListTile(
              title: const Text("Used Only"),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context);
                // ← الفلاترة بناءً على Used
              },
            ),
            ListTile(
              title: const Text("Damage Only"),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context);
                // ← الفلاترة بناءً على Damage
              },
            ),
            verticalSpace(20.h),
            AppTextButton(
              backgroundColor: ColorsManager.darkBlue(context), // مثال لون حسب الثيم
              buttonText: "Apply Filters",
              textStyle: TextStyles.font16WhiteSemiBold(context), // لازم تعدل TextStyles تاخذ context
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}