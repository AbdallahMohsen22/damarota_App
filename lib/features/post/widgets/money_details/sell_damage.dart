// ignore_for_file: must_be_immutable

import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/widgets/money_details/widget/keys.dart';
import 'package:damarota_new/features/post/widgets/tax_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;
import 'package:damarota_new/generated/l10n.dart';

import '../../../../core/theming/colors.dart';
import '../../model/post_model.dart';

class SellDamage extends StatelessWidget {
  const SellDamage({Key? key, this.postModel, this.showGridView = false})
    : super(key: key);

  final Post? postModel;
  final bool? showGridView;

  @override
  Widget build(BuildContext context) {
    final post = postModel?.post;
    final damage = post?.damage;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    // ✅ خلفية بيضاء في Light mode فقط، كما طُلب
    final containerColor = isDark ? null : Colors.white;
    // ✅ الصف ده سطر واحد بس (مش يومي/شهري)، فالأيقونة بتاخد labelColor
    // (أسود في Light / أبيض في Dark) بدل الدهب، بالظبط زي النص الأصلي.
    final labelColor = isDark ? Colors.white70 : Colors.black;

    final lossTypeVal = damage?.lossType ?? post?.lossType;

    String formatPrice(num? price, [num? conversionRate]) {
      final value = price ?? 0;
      if (value == 0) return S.of(context).askingPrice;

      final convertedValue = conversionRate != null
          ? (value / conversionRate).round()
          : value.round();
      return intl.NumberFormat.decimalPattern().format(convertedValue);
    }

    final sellingPrice = formatPrice(
      damage?.typingNumder ?? post?.usedAndNew?.sellingPriceNumber,
    ); // AED
    final sellingPriceUSD = formatPrice(
      damage?.typingNumder ?? post?.usedAndNew?.sellingPriceNumber,
      3.67,
    ); // USD

    final damageTitleStyle = TextStyles.pfontsectionfuelnotbold(
      context,
    ).copyWith(fontSize: 8, fontWeight: FontWeight.w400);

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
        // ✅ FIX: يملأ العرض بالكامل
        width: double.infinity,
        color: containerColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // if (showGridView == true &&
              //     ((damage?.primaryDamage?.isNotEmpty ?? false) ||
              //         (damage?.secondaryDamage?.isNotEmpty ?? false)))
              //   SingleChildScrollView(
              //     scrollDirection: Axis.horizontal,
              //     child: Row(
              //       children: [
              //         if (damage?.primaryDamage != null &&
              //             damage!.primaryDamage!.isNotEmpty) ...[
              //           TaxTile(string: '${S.of(context).damage1}: '),
              //           for (final item in damage.primaryDamage!)
              //             Text(
              //               '$item, ',
              //               style: TextStyles.font9BlackBold(context),
              //             ),
              //         ],
              //         if (damage?.secondaryDamage != null &&
              //             damage!.secondaryDamage!.isNotEmpty) ...[
              //           TaxTile(string: '${S.of(context).damage2}: '),
              //           for (final item in damage.secondaryDamage!)
              //             Text(
              //               '$item, ',
              //               style: TextStyles.font9BlackBold(context),
              //             ),
              //         ],
              //       ],
              //     ),
              //   ),
              // const SizedBox(height: 8),

              /// السعر والخصائص في صف واحد
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// السعر بالدرهم
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Container(
                          child: sellingPrice == S.of(context).askingPrice
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    currencyLabel('aed', labelColor),

                                    Text(
                                      " " + S.of(context).askUs,
                                      style: TextStyles.numbers(context)
                                          .copyWith(
                                            fontSize: 14.sp,
                                            foreground:
                                                ColorsManager.deepGoldPaint(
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
                                      ' $sellingPrice',
                                      style: TextStyles.numbers(context)
                                          .copyWith(
                                            foreground:
                                                ColorsManager.deepGoldPaint(
                                                  context,
                                                ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.sp,
                                          ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),

                  /// خصائص المركبة الوسطية
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (lossTypeVal != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Keys(
                            title: S.of(context).lossType,
                            value: lossTypeVal,
                            titleStyle: damageTitleStyle,
                          ),
                        ),
                    ],
                  ),

                  /// السعر بالدولار
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Container(
                          child: sellingPriceUSD == S.of(context).askingPrice
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${S.of(context).askUs} ',
                                      style: TextStyles.numbers(context)
                                          .copyWith(
                                            fontSize: 14.sp,
                                            foreground:
                                                ColorsManager.deepGoldPaint(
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
                                      style: TextStyles.numbers(context)
                                          .copyWith(
                                            foreground:
                                                ColorsManager.deepGoldPaint(
                                                  context,
                                                ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.sp,
                                          ),
                                    ),
                                    currencyLabel('usd', labelColor),
                                  ],
                                ),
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
