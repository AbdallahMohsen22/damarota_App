// ignore_for_file: must_be_immutable

import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/widgets/tax_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:intl/intl.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../model/post_model.dart';

class SellUsedDetails extends StatelessWidget {
  SellUsedDetails({required this.postModel, super.key});
  final Post postModel;

  String _translatePaymentMethodForDisplay(BuildContext context, String? raw) {
    switch (raw) {
      case "Cash":
      case "Cash Payment":
      case "CashPayment":
        return S.of(context).paymentMethodCash;
      case "Bank Transfer":
        return S.of(context).paymentMethodBankTransfer;
      case "Personal Cheques":
      case "PersonalCheques":
        return S.of(context).paymentMethodPersonalCheques;
      case "Bank Loan":
        return S.of(context).paymentMethodBankLoan;
      default:
        return raw ?? S.of(context).notAvailable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = postModel.post;
    if (post == null || post.usedAndNew == null) {
      return const SizedBox.shrink();
    }

    final usedAndNew = post.usedAndNew!;

    final sellingPrice = usedAndNew.sellingPriceNumber != null
        ? NumberFormat.decimalPattern().format(
            usedAndNew.sellingPriceNumber!.round(),
          )
        : S.of(context).notAvailable;

    final sellingPriceUSD = usedAndNew.sellingPriceNumber != null
        ? NumberFormat.decimalPattern().format(
            (usedAndNew.sellingPriceNumber! * 3.6).round(),
          )
        : S.of(context).notAvailable;

    final monthlyPrice = usedAndNew.monthlyPriceNumder != null
        ? NumberFormat.decimalPattern().format(
            usedAndNew.monthlyPriceNumder!.round(),
          )
        : S.of(context).notAvailable;

    final monthlyPriceUSD = usedAndNew.monthlyPriceNumder != null
        ? NumberFormat.decimalPattern().format(
            usedAndNew.monthlyPriceNumder!.round(),
          )
        : S.of(context).notAvailable;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (usedAndNew.warranty != null || usedAndNew.sellingUAEOnly != null)
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (usedAndNew.warranty != null)
                    TaxTile(string: usedAndNew.warranty!),
                  if (usedAndNew.sellingUAEOnly != null)
                    TaxTile(string: usedAndNew.sellingUAEOnly!),
                ],
              ),
            ),
          verticalSpace(8.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (usedAndNew.sellingPriceasking != null &&
                  usedAndNew.sellingPriceasking != 'Asking')
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$sellingPrice ${S.of(context).aed}',
                      style: TextStyles.font13BlackBold(context),
                    ),
                    Text(
                      _translatePaymentMethodForDisplay(
                        context,
                        usedAndNew.paymentMethod,
                      ),
                      style: TextStyles.font13BlackBold(context),
                    ),
                    Text(
                      '$sellingPriceUSD ${S.of(context).usd}',
                      style: TextStyles.font13BlackBold(context),
                    ),
                  ],
                ),
              if (usedAndNew.paymentMethod != null &&
                  usedAndNew.paymentMethod != 'Cash')
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      S.of(context).monthlySuffix(monthlyPrice),
                      style: TextStyles.font13BlackBold(context),
                    ),
                    Text(
                      S.of(context).monthlySuffix(monthlyPriceUSD),
                      style: TextStyles.font13BlackBold(context),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
