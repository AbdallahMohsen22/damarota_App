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

class SellUsedDetailes extends StatelessWidget {
  final Post? postModel;
  final bool? isCompact;
  final bool? showFullDetails;
  final bool? showGridView;

  const SellUsedDetailes({
    this.postModel,
    this.isCompact = false,
    this.showFullDetails = false,
    this.showGridView = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Return empty container if postModel is null
    if (postModel == null || postModel?.post == null) {
      return Container();
    }

    // ✅ FIX: Theme-aware colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color!;
    final labelColor = isDark ? Colors.grey.shade400 : Colors.black;
    final goldColor = Theme.of(context).primaryColor;
    // ✅ خلفية بيضاء في Light mode فقط، كما طُلب
    final containerColor = isDark ? null : Colors.white;
    // ✅ الأيقونة (aed/usd) لازم تفضل labelColor (أسود Light / أبيض Dark)
    // في كل الحالات — سطر واحد أو سطرين — والرقم بس هو اللي بياخد الدهب.

    final post = postModel!.post!;
    final usedAndNew = post.usedAndNew;

    // ✅ NEW: نفس عائلة الخط (fontFamily) المستخدمة في السعر/AED/USD
    // (TextStyles.numbers) — بناخدها بس عشان نطبقها على تيكست وسيلة
    // الدفع في النص، من غير ما نغيّر حجمه أو سمكه.
    final numbersFontFamily = TextStyles.numbers(context).fontFamily;

    String formatPrice(num? price, [num? conversionRate]) {
      final value = price ?? 0;
      if (value == 0) return S.of(context).askingPrice;

      final convertedValue = conversionRate != null
          ? (value * conversionRate).round()
          : value.round();

      final formatter = intl.NumberFormat.decimalPattern('en_US');
      return formatter.format(convertedValue);
    }

    final sellingPriceasking = usedAndNew?.sellingPriceasking;
    final sellingPriceNumber = usedAndNew?.sellingPriceNumber;
    final monthlyPriceasking = usedAndNew?.monthlyPriceasking;
    final monthlyPriceNumder = usedAndNew?.monthlyPriceNumder;
    final paymentMethod = usedAndNew?.paymentMethod;
    final isrental = post.businessGate == "Rental";
    final sellingPrice = formatPrice(sellingPriceNumber);
    final sellingPriceUSD = formatPrice(sellingPriceNumber, 0.2722);
    final monthlyPriceAED = formatPrice(monthlyPriceNumder);
    final monthlyPriceUSD = formatPrice(monthlyPriceNumder, 0.2722);

    // ✅ NEW: كلمة AED/USD بنفس فونت السعر بالظبط (TextStyles.numbers)
    // بدل فونت الـ Theme العادي بتاع CurrencyIcon، عشان تتساوى بصريًا
    // مع الرقم جمبها بدل ما تبان واطية.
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

    // ✅ NEW: بيبني الصفين (أيقونة/ليبل + سعر) كـ Table:
    // - كل TableRow بياخد نفس الارتفاع ويتمركز رأسيًا => الأيقونة/الليبل
    //   دايمًا في نص السعر بتاعه على نفس السطر.
    // - عمود السعر محاذاة وسط وعرضه = أكبر عرض بين السطرين => السعر
    //   الشهري (الأصغر) بيتمركز جوه عرض السعر الرئيسي (الأكبر).
    // - عمود الأيقونة/الليبل دلوقتي محاذاة "وسط" برضو (زي عمود السعر
    //   بالظبط) => الأيقونة الأصغر في السطر التاني بتتمركز جوه عرض
    //   الأيقونة الأكبر في السطر الأول، بنفس فكرة السعر.
    Widget priceTable({
      required Widget labelTop,
      required Widget labelBottom,
      required Widget priceTop,
      required Widget priceBottom,
      required bool labelFirst, // true = يسار (AED), false = يمين (USD)
    }) {
      Widget wrapTop(Widget child) => Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: child,
      );
      Widget wrapBottom(Widget child) => Padding(
        padding: EdgeInsets.only(top: 2.h),
        child: child,
      );

      return Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: IntrinsicColumnWidth(),
          1: IntrinsicColumnWidth(),
        },
        children: [
          TableRow(
            children: labelFirst
                ? [
                    Align(
                      alignment: Alignment.center,
                      child: wrapTop(labelTop),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: wrapTop(
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: priceTop,
                        ),
                      ),
                    ),
                  ]
                : [
                    Align(
                      alignment: Alignment.center,
                      child: wrapTop(priceTop),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: wrapTop(
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: labelTop,
                        ),
                      ),
                    ),
                  ],
          ),
          TableRow(
            children: labelFirst
                ? [
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(labelBottom),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: priceBottom,
                        ),
                      ),
                    ),
                  ]
                : [
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(priceBottom),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: labelBottom,
                        ),
                      ),
                    ),
                  ],
          ),
        ],
      );
    }

    bool isBothAsking() {
      return sellingPriceasking == "Asking" &&
          (monthlyPriceasking == "Asking" ||
              monthlyPriceasking == 'Asking Price' ||
              monthlyPriceAED == S.of(context).askingPrice);
    }

    bool isTowRowNotAsking() {
      return paymentMethod != "Cash Payment" &&
          sellingPriceasking != "Asking" &&
          monthlyPriceasking != "Asking";
    }

    Widget buildLeftPrices() {
      if (isBothAsking()) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            currencyLabel('aed', labelColor),
            Text(
              ' ${S.of(context).askUs}',
              style: TextStyles.numbers(context).copyWith(
                fontSize: 14.sp,
                foreground: ColorsManager.deepGoldPaint(context),
              ),
            ),
          ],
        );
      }

      if (isTowRowNotAsking()) {
        return priceTable(
          labelFirst: true,
          labelTop: currencyLabel('aed', labelColor),
          labelBottom: Text(
            '${S.of(context).month} /',
            style: TextStyles.pfontsectionfuelgold(context).copyWith(
              fontSize: 8.5.sp,
              color: isDark ? Colors.grey.shade400 : Colors.grey,
              height: 1.0,
            ),
          ),
          priceTop: Text(
            '$sellingPrice',
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          priceBottom: Text(
            '$monthlyPriceAED',
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }
      if (paymentMethod == "Cash Payment" || paymentMethod == "CashPayment") {
        if (sellingPriceasking == "Asking") {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              currencyLabel('aed', labelColor),
              Text(
                " " + S.of(context).askUs,
                style: TextStyles.numbers(context).copyWith(
                  fontSize: 14.sp,
                  foreground: ColorsManager.deepGoldPaint(context),
                ),
              ),
            ],
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              currencyLabel('aed', labelColor),
              Text(
                " " + '$sellingPrice',
                style: TextStyles.numbers(context).copyWith(
                  foreground: ColorsManager.deepGoldPaint(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
            ],
          );
        }
      } else {
        return priceTable(
          labelFirst: true,
          labelTop: currencyLabel('aed', labelColor),
          labelBottom: Text(
            '${S.of(context).month} /',
            style: TextStyles.pfontsectionfuelgold(context).copyWith(
              fontSize: 8.5.sp,
              color: isDark ? Colors.grey.shade400 : Colors.grey,
              height: 1.0,
            ),
          ),
          priceTop: Text(
            sellingPriceasking == "Asking"
                ? S.of(context).askUs
                : '$sellingPrice',
            style: sellingPriceasking == "Asking"
                ? TextStyles.numbers(context).copyWith(
                    height: 1.0,
                    foreground: ColorsManager.deepGoldPaint(context),
                  )
                : TextStyles.numbers(context).copyWith(
                    foreground: ColorsManager.deepGoldPaint(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    height: 1.0,
                  ),
          ),
          priceBottom: Text(
            monthlyPriceasking == "Asking"
                ? S.of(context).askUs
                : '$monthlyPriceAED',
            style: monthlyPriceasking == "Asking"
                ? TextStyles.numbers(context).copyWith(
                    // color: textColor,
                    height: 1.0,
                    foreground: ColorsManager.deepGoldPaint(context),
                  )
                : TextStyles.numbers(context).copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: TextStyles.pfontsectionfuelnotbold(
                      context,
                    ).fontSize,
                    height: 1.0,
                  ),
          ),
        );
      }
    }

    Widget buildRightPrices() {
      if (isBothAsking()) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${S.of(context).askUs} ',
              style: TextStyles.numbers(context).copyWith(
                fontSize: 14.sp,
                foreground: ColorsManager.deepGoldPaint(context),
              ),
            ),
            currencyLabel('usd', labelColor),
          ],
        );
      }
      if (isTowRowNotAsking()) {
        return priceTable(
          labelFirst: false,
          labelTop: currencyLabel('usd', labelColor),
          labelBottom: Text(
            '/ ${S.of(context).month}',
            style: TextStyles.bfontpostcardetailsgold(context).copyWith(
              fontSize: 8.5.sp,
              color: isDark ? Colors.grey.shade400 : Colors.grey,
              height: 1.0,
            ),
          ),
          priceTop: Text(
            '$sellingPriceUSD',
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          priceBottom: Text(
            '$monthlyPriceUSD',
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }

      if (paymentMethod == "Cash Payment" || paymentMethod == "CashPayment") {
        if (sellingPriceasking == "Asking") {
          return Opacity(
            opacity: 0,
            child: Text(
              S.of(context).cashOnly,
              style: TextStyles.bfontpostcardetailsgold(context),
            ),
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$sellingPriceUSD ',
                style: TextStyles.numbers(context).copyWith(
                  foreground: ColorsManager.deepGoldPaint(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
              currencyLabel('usd', labelColor),
            ],
          );
        }
      } else {
        return priceTable(
          labelFirst: false,
          labelTop: currencyLabel('usd', labelColor),
          labelBottom: Text(
            '/ ${S.of(context).month}',
            style: TextStyles.bfontpostcardetailsgold(context).copyWith(
              fontSize: 8.5.sp,
              color: isDark ? Colors.grey.shade400 : Colors.grey,
              height: 1.0,
            ),
          ),
          priceTop: Text(
            sellingPriceasking == "Asking"
                ? S.of(context).askUs
                : '$sellingPriceUSD',
            style: sellingPriceasking == "Asking"
                ? TextStyles.numbers(context).copyWith(
                    height: 1.0,
                    foreground: ColorsManager.deepGoldPaint(context),
                  )
                : TextStyles.numbers(context).copyWith(
                    foreground: ColorsManager.deepGoldPaint(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    height: 1.0,
                  ),
          ),
          priceBottom: Text(
            monthlyPriceasking == "Asking"
                ? S.of(context).askUs
                : '$monthlyPriceUSD',
            style: monthlyPriceasking == "Asking"
                ? TextStyles.numbers(context).copyWith(
                    // color: labelColor,
                    height: 1.0,
                    foreground: ColorsManager.deepGoldPaint(context),
                  )
                : TextStyles.numbers(context).copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w700,
                    fontSize: TextStyles.pfontsectionfuelnotbold(
                      context,
                    ).fontSize,
                    height: 1.0,
                  ),
          ),
        );
      }
    }

    String normalizePaymentMethod(String? paymentMethod) {
      if (paymentMethod == null || paymentMethod.isEmpty) return "";
      String normalized = paymentMethod.replaceAll(
        'PersonalCheques',
        'Personal Cheques',
      );
      normalized = normalized.replaceAll('CashPayment', 'Cash Payment');
      return normalized;
    }

    String _translatePaymentMethodForDisplay(
      BuildContext context,
      String normalized,
    ) {
      switch (normalized) {
        case "Cash Payment":
          return S.of(context).paymentMethodCash;
        case "Bank Transfer":
          return S.of(context).paymentMethodBankTransfer;
        case "Personal Cheques":
          return S.of(context).paymentMethodPersonalCheques;
        case "Bank Loan":
          return S.of(context).paymentMethodBankLoan;
        default:
          return normalized;
      }
    }

    Widget buildCenteredPaymentMethod() {
      if (usedAndNew?.paymentMethod == null) return Container();
      final normalizedPaymentMethod = normalizePaymentMethod(
        usedAndNew?.paymentMethod,
      );
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _translatePaymentMethodForDisplay(context, normalizedPaymentMethod),
            // ✅ نفس عائلة فونت الأرقام/AED (من غير ما نلمس الـ size أو
            // الـ weight الأصليين) عشان يقع بصريًا على نفس سطر الأيقونة.
            style: TextStyles.pfontsectionfuelnotbold(context).copyWith(
              fontSize: 10.sp,
              fontFamily: numbersFontFamily,
              // ✅ FIX: Theme-aware text color
              color: isDark ? Colors.grey.shade300 : Colors.black87,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ),
      );
    }

    Widget buildCompactBottomSection() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: buildLeftPrices()),
          Expanded(child: buildCenteredPaymentMethod()),
          FittedBox(fit: BoxFit.scaleDown, child: buildRightPrices()),
        ],
      );
    }

    Widget buildRegularBottomSection() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: buildLeftPrices()),
          Expanded(child: buildCenteredPaymentMethod()),
          FittedBox(fit: BoxFit.scaleDown, child: buildRightPrices()),
        ],
      );
    }

    final useStackedBottomSection =
        isCompact == true || MediaQuery.sizeOf(context).width < 430;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        color: containerColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (usedAndNew?.warranty != null &&
                  usedAndNew?.sellingUAEOnly != null &&
                  showGridView == true &&
                  (!isCompact! || (isCompact! && showFullDetails!)))
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TaxTile(string: usedAndNew!.warranty!),
                      TaxTile(string: usedAndNew.sellingUAEOnly!),
                    ],
                  ),
                ),
              verticalSpace(3),
              useStackedBottomSection
                  ? buildCompactBottomSection()
                  : buildRegularBottomSection(),
            ],
          ),
        ),
      ),
    );
  }
}
