import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/post_form_option_labels.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/helpers/thousands_separator_formatter.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../../generated/l10n.dart';
import '../../filtering_sorting/sort_filter_variable.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';

class PriceInformationSection extends StatefulWidget {
  final Map<String, dynamic> config;
  final String postType;

  const PriceInformationSection({
    super.key,
    required this.config,
    required this.postType,
  });

  @override
  State<PriceInformationSection> createState() =>
      _PriceInformationSectionState();
}

class _PriceInformationSectionState extends State<PriceInformationSection> {
  bool _showMonthlyPrice = false;

  /// Web: show monthly price row for ANY non-'Cash Payment' selection
  void _updateMonthlyPriceVisibility(String? pm) {
    setState(() {
      _showMonthlyPrice = pm != null && pm.isNotEmpty && pm != 'Cash Payment';
      sortIsRent = _showMonthlyPrice;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final cubit = context.read<BasePostFormCubit>();
        _updateMonthlyPriceVisibility(cubit.paymentMethodValue);
      } catch (_) {}
    });
  }

  /// Shared display-label mapping: shows "Ask us" instead of raw "Asking"
  /// while leaving the underlying stored/sent value untouched.
  // String _priceOptionLabel(BuildContext context, String value) {
  //   if (value == 'Asking') return S.of(context).askUsLowercase;
  //   return value;
  // }
  // NEW
  String _priceOptionLabel(BuildContext context, String value) {
    switch (value) {
      case 'Asking':
        return S.of(context).askUsLowercase;
      case 'Typing...':
        return S.of(context).priceOptionTyping;
      case 'Ask us':
        return S.of(context).nonCashAskUs;
      case 'Add price':
        return S.of(context).nonCashAddPrice;
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BasePostFormCubit>();
    final showPaymentMethod = widget.config['paymentMethod'] == true;
    final showUaePrice = widget.config['uaePrice'] == true;
    final showCurrentBid = widget.config['currentBid'] == true;
    final showDailyPrice = widget.config['dailyPrice'] == true;
    final showRentType = widget.config['rentType'] == true;

    final isExportCountrySelected =
        cubit.sellingCountryValue == 'Selling To Export only' ||
        cubit.sellingCountryValue == 'UAE & Export Selling';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).priceInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(12),
              if (showPaymentMethod) ...[
                CustomDropdown(
                  selectedValue: cubit.paymentMethodValue,
                  label: S.of(context).paymentMethod,
                  options: PostFormConstants.paymentMethodList,
                  onChanged: (value) {
                    cubit.updatePaymentMethod(value);
                    _updateMonthlyPriceVisibility(value);
                  },
                ),
                verticalSpace(6),
              ],
              if (showPaymentMethod && _showMonthlyPrice) ...[
                // Web: NON_CASH_PRICE_OPTIONS = ['Ask us', 'Add price']
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: cubit.monthlyPriceAsking,
                        label: S.of(context).monthlyPrice,
                        options: PostFormConstants.nonCashPriceOptions,
                        optionLabelBuilder: _priceOptionLabel,

                        onChanged: (value) =>
                            cubit.updateMonthlyPriceAsking(value),
                      ),
                    ),
                    // Web: amount shows only when 'Add price'; static box shows when 'Ask us'
                    if (cubit.monthlyPriceAsking == S.of(context).addPrice) ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: AppTextFormField(
                          // hintText: 'Amount',
                          hintText: S.of(context).amountHint,
                          controller: cubit.monthlyPriceNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return S.of(context).pleaseEnterMonthlyPrice;
                            }
                            return null;
                          },
                          onChange: (value) => cubit.updateMonthlyPrice(
                            value.replaceAll(',', ''),
                          ),
                        ),
                      ),
                    ] else if (cubit.monthlyPriceAsking ==
                        S.of(context).askUsLowercase) ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            border: Border.all(color: const Color(0xFFEDEDED)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            S.of(context).askUsLowercase,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF242424),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                verticalSpace(6),
              ],
              if (showUaePrice) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: cubit.sellingPriceAsking,
                        label: S.of(context).uaePrice,
                        options: PostFormConstants.sellingPriceList,
                        optionLabelBuilder: _priceOptionLabel,
                        onChanged: (value) =>
                            cubit.updateSellingPriceAsking(value),
                      ),
                    ),
                    if (cubit.sellingPriceAsking == 'Typing...') ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: AppTextFormField(
                          hintText: S.of(context).amountHint,
                          controller: cubit.sellingPriceNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              // return 'Please enter UAE price';
                              return S.of(context).pleaseEnterSellingPrice;
                            }
                            return null;
                          },
                          onChange: (value) => cubit.updateSellingPrice(
                            value.replaceAll(',', ''),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                verticalSpace(6),
              ],
              if (showCurrentBid) ...[
                // Web: NON_CASH_PRICE_OPTIONS = ['Ask us', 'Add price']; amount for 'Add price', static for 'Ask us'
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: cubit.sellingPriceAsking,
                        label: S.of(context).currentBid,
                        options: PostFormConstants.nonCashPriceOptions,
                        optionLabelBuilder: _priceOptionLabel,

                        onChanged: (value) =>
                            cubit.updateSellingPriceAsking(value),
                      ),
                    ),
                    if (cubit.sellingPriceAsking == S.of(context).addPrice) ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: AppTextFormField(
                          hintText: S.of(context).amountHint,
                          controller: cubit.sellingPriceNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              // return 'Please enter bid amount';
                              return S.of(context).pleaseEnterCurrentBidAmount;
                            }
                            return null;
                          },
                          onChange: (value) => cubit.updateSellingPrice(
                            value.replaceAll(',', ''),
                          ),
                        ),
                      ),
                    ] else if (cubit.sellingPriceAsking ==
                        S.of(context).askUsLowercase) ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            border: Border.all(color: const Color(0xFFEDEDED)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            S.of(context).askUsLowercase,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF242424),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                verticalSpace(6),
              ],
              if (showDailyPrice) ...[
                // Web: MONTHLY_PRICE_LIST=['Asking','Typing...']; 'Asking' → static box, 'Typing...' → amount field
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: cubit.monthlyPriceAsking,
                        label: S.of(context).dailyPrice,
                        options: PostFormConstants.monthlyPriceList,
                        optionLabelBuilder: _priceOptionLabel,
                        onChanged: (value) =>
                            cubit.updateMonthlyPriceAsking(value),
                      ),
                    ),
                    if (cubit.monthlyPriceAsking == 'Typing...') ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: AppTextFormField(
                          hintText: S.of(context).amountHint,
                          controller: cubit.monthlyPriceNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              // return 'Please enter daily amount';
                              return S.of(context).pleaseEnterAmount;
                            }
                            return null;
                          },
                          onChange: (value) => cubit.updateMonthlyPrice(
                            value.replaceAll(',', ''),
                          ),
                        ),
                      ),
                    ] else if (cubit.monthlyPriceAsking ==
                        S.of(context).asking) ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            border: Border.all(color: const Color(0xFFEDEDED)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            S.of(context).askUsLowercase,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF242424),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                verticalSpace(6),
              ],
              if (showRentType) ...[
                // Rent Type dropdown (web: RENT_TYPE_LIST)
                CustomDropdown(
                  selectedValue: cubit.rentTypeValue,
                  label: S.of(context).rentType,
                  options: PostFormConstants.rentTypeList,
                  optionLabelBuilder: PostFormOptionLabels.translate,

                  onChanged: (value) => cubit.updateRentTypeValue(value),
                ),
                verticalSpace(6),

                // Web: after selecting rent type, show Price (rentType) dropdown
                // 'Asking' → static box, 'Typing...' → amount field
                if (cubit.rentTypeValue != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: CustomDropdown(
                          selectedValue: cubit.rentTypePriceAsking,
                          // label: 'Price (${cubit.rentTypeValue})',
                          label: S
                              .of(context)
                              .rentTypePriceLabel(cubit.rentTypeValue ?? ''),

                          options: PostFormConstants.monthlyPriceList,
                          optionLabelBuilder: _priceOptionLabel,
                          onChanged: (value) =>
                              cubit.updateRentTypePriceAsking(value),
                        ),
                      ),
                      if (cubit.rentTypePriceAsking == 'Typing...') ...[
                        horizontalSpace(8),
                        Expanded(
                          flex: 1,
                          child: AppTextFormField(
                            hintText: S.of(context).amountHint,
                            controller: cubit.rentTypePriceNumberController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              ThousandsSeparatorInputFormatter(),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                // return 'Please enter price';
                                return S.of(context).pleaseEnterAmount;
                              }
                              return null;
                            },
                            onChange: (value) => cubit.updateRentTypePriceValue(
                              value.replaceAll(',', ''),
                            ),
                          ),
                        ),
                      ] else if (cubit.rentTypePriceAsking ==
                          S.of(context).asking) ...[
                        horizontalSpace(8),
                        Expanded(
                          flex: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              border: Border.all(
                                color: const Color(0xFFEDEDED),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              S.of(context).askUsLowercase,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF242424),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  verticalSpace(6),
                ],
              ],
              if (isExportCountrySelected) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: cubit.exportPriceAsking,
                        label: S.of(context).exportPrice,
                        options: PostFormConstants.exportPriceList,
                        optionLabelBuilder: _priceOptionLabel,
                        onChanged: (value) =>
                            cubit.updateExportPriceAsking(value),
                      ),
                    ),
                    if (cubit.exportPriceAsking == 'Typing...') ...[
                      horizontalSpace(8),
                      Expanded(
                        flex: 1,
                        child: AppTextFormField(
                          // hintText: 'Amount',
                          hintText: S.of(context).amountHint,
                          controller: cubit.exportPriceNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              // return 'Please enter export price';
                              return S.of(context).pleaseEnterExportPrice;
                            }
                            return null;
                          },
                          onChange: (value) => cubit.updateExportPrice(
                            value.replaceAll(',', ''),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                verticalSpace(6),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
