// // ignore_for_file: must_be_immutable
//
// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/features/post/widgets/tax_tile.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../core/shared_constabts.dart';
// import '../model/post_model.dart';
//
// class MoneyDetailes extends StatelessWidget {
//   MoneyDetailes({this.postModel, super.key});
//   Post? postModel;
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.w),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               TaxTile(string: postModel!.usedAndNew!.warranty!),
//               profileBusinessGate == ''
//                   ? TaxTile(
//                       string: postModel!.usedAndNew!.sellingUAEOnly!,
//                     )
//                   : Container(),
//             ],
//           ),
//           verticalSpace(20.h),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               postModel!.usedAndNew!.sellingPriceasking != 'Asking'
//                   ? Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           '${(postModel!.usedAndNew!.sellingPriceNumber.toS).round()} AED',
//                           // '5000 AED',
//                           style: TextStyles.font13BlackBold,
//                         ),
//                         Text(
//                           '${((postModel!.usedAndNew!.sellingPriceNumber! * 3.6).round()).toString()} USD',
//                           // ' USD',
//                           style: TextStyles.font13BlackBold,
//                         ),
//                       ],
//                     )
//                   : Text(
//                       // postModel!.usedAndNew!.sellingPriceasking!,
//                       '5000 AED',
//                       style: TextStyles.font13BlackBold,
//                     ),
//               // postModel!.monthlyPriceasking != 'Asking'
//               //     ? Text(
//               //         '${postModel!.monthlyPriceNumder.toString()} Monthely',
//               //         style: TextStyles.font13BlackBold,
//               //       )
//               //     : Container(),
//               postModel!.usedAndNew!.paymentMethod != 'Cash'
//                   ? Text(
//                       'Current Bid',
//                       style: TextStyles.font13BlackBold,
//                     )
//                   : Container(),
//               Center(
//                 child: Text(
//                   postModel!.usedAndNew!.paymentMethod!,
//                   style: TextStyles.font13BlackBold,
//                 ),
//               ),
//             ],
//           ),
//           postModel!.usedAndNew!.sellingPriceasking == 'Asking'
//               ? Text(
//                   'Ask the advertiser about the price',
//                   style: TextStyles.font13BlackBold,
//                 )
//               : Container(),
//         ],
//       ),
//     );
//   }
// }
