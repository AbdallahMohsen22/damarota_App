import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;
import 'package:damarota_new/generated/l10n.dart';
import '../../../../core/theming/colors.dart';
import '../../model/post_model.dart';
import '../currency_icon.dart';

// ignore_for_file: must_be_immutable

class RentPricenNew extends StatelessWidget {
  final Post? postModel;
  final bool? isCompact;
  final bool? showFullDetails;

  const RentPricenNew({
    this.postModel,
    this.isCompact = false,
    this.showFullDetails = false,
    super.key,
  });

  String _rentTypeLabel(BuildContext context, String? rentType) {
    switch (rentType) {
      case 'Weekly':
        return S.of(context).weeklyPriceLabel;
      case 'Monthly':
        return S.of(context).monthlyPriceLabel;
      case 'Yearly':
        return S.of(context).yearlyPriceLabel;
      default:
        return S.of(context).monthlyPriceLabel;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (postModel == null || postModel?.post == null) {
      return Container();
    }

    final post = postModel!.post!;
    final usedAndNew = post.usedAndNew;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.white70 : Colors.black;
    final greyColor = isDark ? Colors.grey.shade400 : Colors.grey;
    final containerColor = isDark ? null : Colors.white;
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

    final sellingPrice = formatPrice(sellingPriceNumber);
    final sellingPriceUSD = formatPrice(sellingPriceNumber, 0.2722);
    final monthlyPriceAED = formatPrice(monthlyPriceNumder);
    final monthlyPriceUSD = formatPrice(monthlyPriceNumder, 0.2722);

    final String? rentTypeValue =
        post.rentType != null && post.rentType!.isNotEmpty
        ? post.rentType![0]
        : null;

    // ✅ FIX: منطق واضح للحالات الأربعة بدل الـ if/else المتشابكة
    // daily  = sellingPriceasking/sellingPriceNumber  (السطر العلوي)
    // rentType = monthlyPriceasking/monthlyPriceNumder (السطر السفلي)
    final bool dailyIsAsking =
        sellingPriceasking == "Asking" ||
        sellingPriceasking == null ||
        sellingPriceNumber == null ||
        sellingPriceNumber == 0;

    final bool rentTypeIsAsking =
        monthlyPriceasking == "Asking" ||
        monthlyPriceasking == "Asking Price" ||
        monthlyPriceasking == null ||
        monthlyPriceNumder == null ||
        monthlyPriceNumder == 0;

    // ✅ كلا السعرين "Ask Us"
    final bool isBothAsking = dailyIsAsking && rentTypeIsAsking;

    // ✅ كلا السعرين فيهم أرقام
    final bool isBothHavePrice = !dailyIsAsking && !rentTypeIsAsking;

    Widget _currencyLabel(
      BuildContext context, {
      required String type,
      required Color color,
      required double fontSize,
    }) {
      final label = type == 'aed' ? S.of(context).aed : S.of(context).usd;
      return Text(
        label,
        style: TextStyles.numbers(context).copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          height: 1.0,
        ),
      );
    }

    Widget _askUsLabel(
      BuildContext context, {
      required Color color,
      required double fontSize,
      bool isGold = false,
    }) {
      return Text(
        S.of(context).askUs,
        style: TextStyles.numbers(context).copyWith(
          color: isGold ? null : color,
          foreground: isGold ? ColorsManager.deepGoldPaint(context) : null,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          height: 1.0,
        ),
      );
    }

    Widget _priceTable({
      required Widget iconTop,
      required Widget iconBottom,
      required Widget priceTop,
      required Widget priceBottom,
      required bool iconFirst,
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
            children: iconFirst
                ? [
                    Align(alignment: Alignment.center, child: wrapTop(iconTop)),
                    Align(
                      alignment: Alignment.center,
                      child: wrapTop(
                        Padding(
                          padding: EdgeInsets.only(left: 4.w),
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
                          padding: EdgeInsets.only(left: 4.w),
                          child: iconTop,
                        ),
                      ),
                    ),
                  ],
          ),
          TableRow(
            children: iconFirst
                ? [
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(iconBottom),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: wrapBottom(
                        Padding(
                          padding: EdgeInsets.only(left: 4.w),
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
                          padding: EdgeInsets.only(left: 4.w),
                          child: iconBottom,
                        ),
                      ),
                    ),
                  ],
          ),
        ],
      );
    }

    // ─────────────────────────────────────────────────────────
    // buildLeftPrices — AED جهة اليسار
    // ─────────────────────────────────────────────────────────
    Widget buildLeftPrices() {
      // الحالة 1: كلا السعرين Ask Us → صف واحد
      if (isBothAsking) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _currencyLabel(
              context,
              type: 'aed',
              color: labelColor,
              fontSize: 14.sp,
            ),
            const SizedBox(width: 4),
            _askUsLabel(
              context,
              color: labelColor,
              fontSize: 14.sp,
              isGold: true,
            ),
          ],
        );
      }

      // الحالة 2: كلا السعرين فيهم أرقام → جدول بسطرين
      if (isBothHavePrice) {
        return _priceTable(
          iconFirst: true,
          iconTop: _currencyLabel(
            context,
            type: 'aed',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'aed',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: Text(
            sellingPrice,
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          priceBottom: Text(
            monthlyPriceAED,
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }

      // الحالة 3: Daily = رقم، Rent Type = Ask Us
      if (!dailyIsAsking && rentTypeIsAsking) {
        return _priceTable(
          iconFirst: true,
          iconTop: _currencyLabel(
            context,
            type: 'aed',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'aed',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: Text(
            sellingPrice,
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          // ✅ FIX: "Ask Us" بدل ما يكون مخفي أو غلط
          priceBottom: _askUsLabel(
            context,
            color: labelColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
            isGold: false,
          ),
        );
      }

      // الحالة 4: Daily = Ask Us، Rent Type = رقم
      if (dailyIsAsking && !rentTypeIsAsking) {
        return _priceTable(
          iconFirst: true,
          iconTop: _currencyLabel(
            context,
            type: 'aed',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'aed',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: _askUsLabel(
            context,
            color: labelColor,
            fontSize: 14.sp,
            isGold: true,
          ),
          priceBottom: Text(
            monthlyPriceAED,
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }

      // fallback
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _currencyLabel(
            context,
            type: 'aed',
            color: labelColor,
            fontSize: 14.sp,
          ),
          const SizedBox(width: 4),
          _askUsLabel(
            context,
            color: labelColor,
            fontSize: 14.sp,
            isGold: true,
          ),
        ],
      );
    }

    // ─────────────────────────────────────────────────────────
    // buildRightPrices — USD جهة اليمين
    // ─────────────────────────────────────────────────────────
    Widget buildRightPrices() {
      // الحالة 1: كلا السعرين Ask Us → صف واحد
      if (isBothAsking) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _askUsLabel(
              context,
              color: labelColor,
              fontSize: 14.sp,
              isGold: true,
            ),
            const SizedBox(width: 4),
            _currencyLabel(
              context,
              type: 'usd',
              color: labelColor,
              fontSize: 14.sp,
            ),
          ],
        );
      }

      // الحالة 2: كلا السعرين فيهم أرقام → جدول بسطرين
      if (isBothHavePrice) {
        return _priceTable(
          iconFirst: false,
          iconTop: _currencyLabel(
            context,
            type: 'usd',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'usd',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: Text(
            sellingPriceUSD,
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          priceBottom: Text(
            monthlyPriceUSD,
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }

      // الحالة 3: Daily = رقم، Rent Type = Ask Us
      if (!dailyIsAsking && rentTypeIsAsking) {
        return _priceTable(
          iconFirst: false,
          iconTop: _currencyLabel(
            context,
            type: 'usd',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'usd',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: Text(
            sellingPriceUSD,
            style: TextStyles.numbers(context).copyWith(
              foreground: ColorsManager.deepGoldPaint(context),
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              height: 1.0,
            ),
          ),
          // ✅ FIX: "Ask Us" بدل ما يكون مخفي
          priceBottom: _askUsLabel(
            context,
            color: labelColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
            isGold: false,
          ),
        );
      }

      // الحالة 4: Daily = Ask Us، Rent Type = رقم
      if (dailyIsAsking && !rentTypeIsAsking) {
        return _priceTable(
          iconFirst: false,
          iconTop: _currencyLabel(
            context,
            type: 'usd',
            color: labelColor,
            fontSize: 14.sp,
          ),
          iconBottom: _currencyLabel(
            context,
            type: 'usd',
            color: greyColor,
            fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize!,
          ),
          priceTop: _askUsLabel(
            context,
            color: labelColor,
            fontSize: 14.sp,
            isGold: true,
          ),
          priceBottom: Text(
            monthlyPriceUSD,
            style: TextStyles.numbers(context).copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: TextStyles.pfontsectionfuelnotbold(context).fontSize,
              height: 1.0,
            ),
          ),
        );
      }

      // fallback
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _askUsLabel(
            context,
            color: labelColor,
            fontSize: 14.sp,
            isGold: true,
          ),
          const SizedBox(width: 4),
          _currencyLabel(
            context,
            type: 'usd',
            color: labelColor,
            fontSize: 14.sp,
          ),
        ],
      );
    }

    // ─────────────────────────────────────────────────────────
    // buildCenter — العنوانين في الوسط
    // ✅ FIX: "Daily Price" يظهر دايمًا لما rentTypeValue موجود،
    //         بغض النظر عن قيمة monthlyPriceasking.
    // ─────────────────────────────────────────────────────────
    Widget buildCenter() {
      if (rentTypeValue == null) return Container();

      // ✅ FIX: الشرط القديم كان بيخفي "Daily Price" لما
      // monthlyPriceasking == "Asking" — وده كان سبب المشكلة.
      // دلوقتي "Daily Price" بيظهر دايمًا لما في rentType محدد.
      //
      // لو البوست فيه سطرين (daily + rent type):
      //   السطر العلوي = "Daily Price"
      //   السطر السفلي = "Weekly/Monthly/Yearly Price"
      //
      // لو البوست فيه سطر واحد بس (كلاهما asking أو مش موجود rent type):
      //   بنعرض العنوان المناسب بس
      final bool showTwoRows = !isBothAsking;

      return SizedBox(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ✅ FIX: "Daily Price" يظهر دايمًا لما showTwoRows = true
            // (يعني مش كلاهما asking) — مش مشروط بقيمة monthlyPriceasking
            if (showTwoRows)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  S.of(context).dailyPrice,
                  style: TextStyles.pfontsectionfuelnotbold(
                    context,
                  ).copyWith(fontSize: 10.sp, fontFamily: numbersFontFamily),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
            SizedBox(height: 4.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _rentTypeLabel(context, rentTypeValue),
                style: TextStyles.pfontsectionfuelnotbold(
                  context,
                ).copyWith(fontSize: 10.sp, fontFamily: numbersFontFamily),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ],
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        color: containerColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              verticalSpace(3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FittedBox(fit: BoxFit.scaleDown, child: buildLeftPrices()),
                  Expanded(child: buildCenter()),
                  FittedBox(fit: BoxFit.scaleDown, child: buildRightPrices()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
