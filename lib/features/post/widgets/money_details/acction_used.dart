// // ignore_for_file: must_be_immutable

// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/features/post/widgets/tax_tile.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart' as intl;
// import 'package:damarota_new/generated/l10n.dart';

// import '../../../../core/theming/colors.dart';
// import '../../model/post_model.dart';

// class UsedAuction extends StatelessWidget {
//   const UsedAuction({
//     required this.postModel,
//     this.showGridView = false,
//     super.key,
//   });
//   final Post? postModel;

//   final bool? showGridView;
//   @override
//   Widget build(BuildContext context) {
//     final post = postModel?.post;
//     if (post == null) {
//       return Center(child: Text(S.of(context).noMotorsAvailableToday));
//     }

//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     // ✅ خلفية بيضاء في Light mode فقط، كما طُلب
//     final containerColor = isDark ? null : Colors.white;
//     // ✅ الصف ده سطر واحد بس (مش يومي/شهري)، فالأيقونة بتاخد labelColor
//     // (أسود في Light / أبيض في Dark) بدل الدهب، بالظبط زي النص الأصلي.
//     final labelColor = isDark ? Colors.white70 : Colors.black;

//     // لون أغمق للشرطة الفاصلة جنب "Loss Type"
//     final dashColor = isDark ? Colors.white54 : Colors.black54;

//     final usedAndNew = post.usedAndNew;
//     final damage = post.damage;
//     final lossTypeVal = damage?.lossType ?? post.lossType;

//     String formatPrice(num? price, [num? conversionRate]) {
//       final value = price ?? 0;
//       if (value == 0) return S.of(context).askingPrice;

//       final convertedValue = conversionRate != null
//           ? (value / conversionRate).round()
//           : value.round();
//       return intl.NumberFormat.decimalPattern().format(convertedValue);
//     }

//     // Fallback: usedAndNew selling price -> damage typing number
//     final rawPrice = usedAndNew?.sellingPriceNumber ?? damage?.typingNumder;
//     final sellingPrice = formatPrice(rawPrice); // AED
//     final sellingPriceUSD = formatPrice(rawPrice, 3.67); // USD
//     final damageTitleStyle = TextStyles.pfontsectionfuelnotbold(
//       context,
//     ).copyWith(fontSize: 9.sp, fontWeight: FontWeight.w400);

//     // ✅ NEW: ستايل موحد لعنوان "Current Price" تحت كل سعر
//     final currentPriceLabelStyle = damageTitleStyle.copyWith(
//       fontSize: 8.sp,
//       fontWeight: FontWeight.w500,
//       color: labelColor,
//     );

//     // ✅ NEW: كلمة AED/USD بنفس فونت السعر بالظبط (TextStyles.numbers)
//     // بدل فونت الـ Theme العادي، عشان تتساوى بصريًا مع الرقم جمبها.
//     Widget currencyLabel(String type, Color color, {double? fontSize}) {
//       final label = type == 'aed' ? S.of(context).aed : S.of(context).usd;
//       return Text(
//         label,
//         style: TextStyles.numbers(context).copyWith(
//           color: color,
//           fontWeight: FontWeight.w700,
//           fontSize: fontSize ?? 14.sp,
//           height: 1.0,
//         ),
//       );
//     }

//     return Directionality(
//       textDirection: TextDirection.ltr,

//       child: Container(
//         // ✅ FIX: يملأ العرض بالكامل بدل ما ياخد عرض المحتوى بس
//         width: double.infinity,
//         color: containerColor,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               if (((usedAndNew?.warranty?.isNotEmpty ?? false) ||
//                       (usedAndNew?.sellingUAEOnly?.isNotEmpty ?? false)) &&
//                   showGridView == true)
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: [
//                       if (usedAndNew?.warranty?.isNotEmpty ?? false)
//                         TaxTile(string: usedAndNew!.warranty!),
//                       if (usedAndNew?.sellingUAEOnly?.isNotEmpty ?? false)
//                         TaxTile(string: usedAndNew!.sellingUAEOnly!),
//                     ],
//                   ),
//                 ),

//               // Show primary/secondary damage for auction damage posts
//               // if (showGridView == true &&
//               //     ((damage?.primaryDamage?.isNotEmpty ?? false) ||
//               //         (damage?.secondaryDamage?.isNotEmpty ?? false)))
//               // SingleChildScrollView(
//               //   scrollDirection: Axis.horizontal,
//               //   child: Row(
//               //     children: [
//               //       if (damage?.primaryDamage != null &&
//               //           damage!.primaryDamage!.isNotEmpty) ...[
//               //         TaxTile(string: '${S.of(context).damage1}: '),
//               //         for (final item in damage.primaryDamage!)
//               //           Text(
//               //             '$item, ',
//               //             style: TextStyles.font9BlackBold(context),
//               //           ),
//               //       ],
//               //       if (damage?.secondaryDamage != null &&
//               //           damage!.secondaryDamage!.isNotEmpty) ...[
//               //         TaxTile(string: '${S.of(context).damage2}: '),
//               //         for (final item in damage.secondaryDamage!)
//               //           Text(
//               //             '$item, ',
//               //             style: TextStyles.font9BlackBold(context),
//               //           ),
//               //       ],
//               //     ],
//               //   ),
//               // ),
//               verticalSpace(8.h),

//               /// السعر والخصائص في صف واحد
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   /// السعر بالدرهم
//                   /// ✅ FIX: "Current Price" دلوقتي تحت صف الأيقونة+السعر
//                   /// مباشرة، وبمنتصف نفس الـ FittedBox (Center) عشان تكون
//                   /// متمركزة تحت الدرهم والسعر بالظبط.
//                   FittedBox(
//                     fit: BoxFit.scaleDown,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         sellingPrice == S.of(context).askingPrice
//                             ? Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   currencyLabel('aed', labelColor),

//                                   Text(
//                                     " " + S.of(context).askUs,
//                                     style: TextStyles.numbers(context).copyWith(
//                                       fontSize: 14.sp,
//                                       foreground: ColorsManager.deepGoldPaint(
//                                         context,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   currencyLabel('aed', labelColor),

//                                   Text(
//                                     " " + sellingPrice,
//                                     style: TextStyles.numbers(context).copyWith(
//                                       foreground: ColorsManager.deepGoldPaint(
//                                         context,
//                                       ),
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 14.sp,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                         // verticalSpace(2.h),
//                         Text(
//                           S.of(context).currentPrice,
//                           textAlign: TextAlign.center,
//                           style: currentPriceLabelStyle,
//                         ),
//                       ],
//                     ),
//                   ),

//                   /// خصائص المركبة الوسطية (Loss Type في سطر واحد مع شرطة غامقة)
//                   Expanded(
//                     child: Center(
//                       child: FittedBox(
//                         fit: BoxFit.scaleDown,
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             if (lossTypeVal != null)
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 2,
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: [
//                                     Text(
//                                       S.of(context).lossType,
//                                       style: damageTitleStyle,
//                                     ),
//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 4,
//                                       ),
//                                       child: Text(
//                                         '|',
//                                         style: TextStyles.font10BlackBold(
//                                           context,
//                                         ),
//                                       ),
//                                     ),
//                                     Text(
//                                       lossTypeVal,
//                                       style: TextStyles.font9BlackBold(context),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),

//                   /// السعر بالدولار
//                   /// ✅ FIX: نفس فكرة الدرهم — "Current Price" تحت صف
//                   /// السعر+أيقونة الدولار، متمركزة بالظبط تحتهم.
//                   FittedBox(
//                     fit: BoxFit.scaleDown,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         sellingPriceUSD == S.of(context).askingPrice
//                             ? Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     '${S.of(context).askUs} ',
//                                     style: TextStyles.numbers(context).copyWith(
//                                       fontSize: 14.sp,
//                                       foreground: ColorsManager.deepGoldPaint(
//                                         context,
//                                       ),
//                                     ),
//                                   ),
//                                   currencyLabel('usd', labelColor),
//                                 ],
//                               )
//                             : Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     '$sellingPriceUSD ',
//                                     style: TextStyles.numbers(context).copyWith(
//                                       foreground: ColorsManager.deepGoldPaint(
//                                         context,
//                                       ),
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 14.sp,
//                                     ),
//                                   ),
//                                   currencyLabel('usd', labelColor),
//                                 ],
//                               ),
//                         // verticalSpace(2.h),
//                         Text(
//                           S.of(context).currentPrice,
//                           textAlign: TextAlign.center,
//                           style: currentPriceLabelStyle,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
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
import 'package:intl/intl.dart' as intl;
import 'package:damarota_new/generated/l10n.dart';

import '../../../../core/theming/colors.dart';
import '../../model/post_model.dart';

class UsedAuction extends StatelessWidget {
  const UsedAuction({
    required this.postModel,
    this.showGridView = false,
    super.key,
  });
  final Post? postModel;

  final bool? showGridView;
  @override
  Widget build(BuildContext context) {
    final post = postModel?.post;
    if (post == null) {
      return Center(child: Text(S.of(context).noMotorsAvailableToday));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    // ✅ خلفية بيضاء في Light mode فقط، كما طُلب
    final containerColor = isDark ? null : Colors.white;
    // ✅ الصف ده سطر واحد بس (مش يومي/شهري)، فالأيقونة بتاخد labelColor
    // (أسود في Light / أبيض في Dark) بدل الدهب، بالظبط زي النص الأصلي.
    final labelColor = isDark ? Colors.white70 : Colors.black;

    // لون أغمق للشرطة الفاصلة جنب "Loss Type"
    final dashColor = isDark ? Colors.white54 : Colors.black54;

    // ✅ نفس عائلة الخط المستخدمة في باقي الودجتس (السعر/AED/USD)
    final numbersFontFamily = TextStyles.numbers(context).fontFamily;

    final usedAndNew = post.usedAndNew;
    final damage = post.damage;
    final lossTypeVal = damage?.lossType ?? post.lossType;

    String formatPrice(num? price, [num? conversionRate]) {
      final value = price ?? 0;
      if (value == 0) return S.of(context).askingPrice;

      final convertedValue = conversionRate != null
          ? (value / conversionRate).round()
          : value.round();
      return intl.NumberFormat.decimalPattern().format(convertedValue);
    }

    // Fallback: usedAndNew selling price -> damage typing number
    final rawPrice = usedAndNew?.sellingPriceNumber ?? damage?.typingNumder;
    final sellingPrice = formatPrice(rawPrice); // AED
    final sellingPriceUSD = formatPrice(rawPrice, 3.67); // USD
    final damageTitleStyle = TextStyles.pfontsectionfuelnotbold(
      context,
    ).copyWith(fontSize: 9.sp, fontWeight: FontWeight.w400);

    // ✅ NEW: ستايل موحد لعنوان "Current Price" تحت كل سعر
    final currentPriceLabelStyle = damageTitleStyle.copyWith(
      fontSize: 8.sp,
      fontWeight: FontWeight.w500,
      color: labelColor,
    );

    // ✅ NEW: كلمة AED/USD بنفس فونت السعر بالظبط (TextStyles.numbers)
    // بدل فونت الـ Theme العادي، عشان تتساوى بصريًا مع الرقم جمبها.
    Widget currencyLabel(String type, Color color, {double? fontSize}) {
      final label = type == 'aed' ? S.of(context).aed : S.of(context).usd;
      return Text(
        label,
        style: TextStyles.numbers(context).copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: fontSize ?? 14.sp,
          height: 1.0,
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,

      child: Container(
        // ✅ FIX: يملأ العرض بالكامل بدل ما ياخد عرض المحتوى بس
        width: double.infinity,
        color: containerColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (((usedAndNew?.warranty?.isNotEmpty ?? false) ||
                      (usedAndNew?.sellingUAEOnly?.isNotEmpty ?? false)) &&
                  showGridView == true)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (usedAndNew?.warranty?.isNotEmpty ?? false)
                        TaxTile(string: usedAndNew!.warranty!),
                      if (usedAndNew?.sellingUAEOnly?.isNotEmpty ?? false)
                        TaxTile(string: usedAndNew!.sellingUAEOnly!),
                    ],
                  ),
                ),

              verticalSpace(8.h),

              /// السعر والخصائص في صف واحد
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// السعر بالدرهم
                  /// ✅ FIX: "Current Price" دلوقتي تحت صف الأيقونة+السعر
                  /// مباشرة، وبمنتصف نفس الـ FittedBox (Center) عشان تكون
                  /// متمركزة تحت الدرهم والسعر بالظبط.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        sellingPrice == S.of(context).askingPrice
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  currencyLabel('aed', labelColor),

                                  Text(
                                    " " + S.of(context).askUs,
                                    style: TextStyles.numbers(context).copyWith(
                                      fontSize: 14.sp,
                                      foreground: ColorsManager.deepGoldPaint(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  currencyLabel('aed', labelColor),

                                  Text(
                                    " " + sellingPrice,
                                    style: TextStyles.numbers(context).copyWith(
                                      foreground: ColorsManager.deepGoldPaint(
                                        context,
                                      ),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ],
                              ),
                        Text(
                          S.of(context).currentPrice,
                          textAlign: TextAlign.center,
                          style: currentPriceLabelStyle,
                        ),
                      ],
                    ),
                  ),

                  /// خصائص المركبة الوسطية (Loss Type في سطر واحد مع شرطة غامقة)
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (lossTypeVal != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      S.of(context).lossType,
                                      style: damageTitleStyle.copyWith(
                                        fontFamily: numbersFontFamily,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Text(
                                        '|',
                                        style:
                                            TextStyles.font10BlackBold(
                                              context,
                                            ).copyWith(
                                              fontFamily: numbersFontFamily,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      lossTypeVal,
                                      style: TextStyles.font9BlackBold(
                                        context,
                                      ).copyWith(fontFamily: numbersFontFamily),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  /// السعر بالدولار
                  /// ✅ FIX: نفس فكرة الدرهم — "Current Price" تحت صف
                  /// السعر+أيقونة الدولار، متمركزة بالظبط تحتهم.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        sellingPriceUSD == S.of(context).askingPrice
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    '${S.of(context).askUs} ',
                                    style: TextStyles.numbers(context).copyWith(
                                      fontSize: 14.sp,
                                      foreground: ColorsManager.deepGoldPaint(
                                        context,
                                      ),
                                    ),
                                  ),
                                  currencyLabel('usd', labelColor),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    '$sellingPriceUSD ',
                                    style: TextStyles.numbers(context).copyWith(
                                      foreground: ColorsManager.deepGoldPaint(
                                        context,
                                      ),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  currencyLabel('usd', labelColor),
                                ],
                              ),
                        Text(
                          S.of(context).currentPrice,
                          textAlign: TextAlign.center,
                          style: currentPriceLabelStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
