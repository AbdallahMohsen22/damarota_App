// // ignore_for_file: must_be_immutable
// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/features/post/widgets/tax_tile.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../model/post_model.dart';

// class AuctionDamage extends StatelessWidget {
//   AuctionDamage({this.postModel, super.key});
//   Post? postModel;

//   @override
//   Widget build(BuildContext context) {
//     var post = postModel!.post!;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.w),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               TaxTile(string: post.damage?.primaryDamage![0] ?? 'Nill'),
//               TaxTile(string: post.damage?.secondaryDamage![0] ?? 'Nill'),
//             ],
//           ),
//           verticalSpace(8.h),

//           /// ✅ FIX: استبدال Spacer-Column-Spacer (بيبوظ لو النص طويل)
//           /// بـ Center + FittedBox عشان يتمركز فعليًا وميعملش overflow
//           Center(
//             child: FittedBox(
//               fit: BoxFit.scaleDown,
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Text(
//                     '${post.damage!.lossType!},',
//                     style: TextStyles.font13BlackBold(context),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/widgets/tax_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../model/post_model.dart';

class AuctionDamage extends StatelessWidget {
  AuctionDamage({this.postModel, super.key});
  Post? postModel;

  @override
  Widget build(BuildContext context) {
    var post = postModel!.post!;

    // ✅ نفس عائلة الخط المستخدمة في باقي الودجتس (السعر/AED/USD)
    final numbersFontFamily = TextStyles.numbers(context).fontFamily;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            children: [
              TaxTile(string: post.damage?.primaryDamage![0] ?? 'Nill'),
              TaxTile(string: post.damage?.secondaryDamage![0] ?? 'Nill'),
            ],
          ),
          verticalSpace(8.h),

          /// ✅ FIX: استبدال Spacer-Column-Spacer (بيبوظ لو النص طويل)
          /// بـ Center + FittedBox عشان يتمركز فعليًا وميعملش overflow
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${post.damage!.lossType!},',
                    style: TextStyles.font13BlackBold(
                      context,
                    ).copyWith(fontFamily: numbersFontFamily),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
