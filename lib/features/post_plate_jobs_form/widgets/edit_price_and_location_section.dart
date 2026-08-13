import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/helpers/thousands_separator_formatter.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../../generated/l10n.dart';
import '../cubit/base_post_form_cubit.dart';
import '../cubit/post_form_state.dart';
import '../data/post_form_constants.dart';

class EditPriceAndLocationSection extends StatefulWidget {
  final Map<String, dynamic> config;
  final String postType;

  const EditPriceAndLocationSection({
    super.key,
    required this.config,
    required this.postType,
  });

  @override
  State<EditPriceAndLocationSection> createState() =>
      _EditPriceAndLocationSectionState();
}

class _EditPriceAndLocationSectionState
    extends State<EditPriceAndLocationSection> {
  /// Normalize old API 'Asking'/'Typing...' to new nonCashPriceOptions format.
  /// nonCashPriceOptions = ['Ask us', 'Add price'] (web: NON_CASH_PRICE_OPTIONS)
  String? _normalizeNonCash(String? value) {
    if (value == 'Asking') return S.of(context).askUsLowercase;
    if (value == 'Typing...') return S.of(context).addPrice;
    return value;
  }

  /// Shared display-label mapping: shows "Ask us" instead of raw "Asking"
  /// while leaving the underlying stored/sent value untouched.
  String _priceOptionLabel(BuildContext context, String value) {
    if (value == 'Asking') return S.of(context).askUsLowercase;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BasePostFormCubit, PostFormState>(
      builder: (context, state) {
        final cubit = context.read<BasePostFormCubit>();
        // Normalized values for nonCashPriceOptions dropdowns
        final monthlyAskingNorm = _normalizeNonCash(cubit.monthlyPriceAsking);
        final currentBidAskingNorm = _normalizeNonCash(
          cubit.sellingPriceAsking,
        );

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

                  // 1. Payment Method
                  if (widget.config['paymentMethod'] == true) ...[
                    CustomDropdown(
                      selectedValue: cubit.paymentMethodValue,
                      label: S.of(context).paymentMethod,
                      options: PostFormConstants.paymentMethodList,
                      onChanged: (value) {
                        cubit.updatePaymentMethod(value);
                      },
                    ),
                    verticalSpace(6),
                    // Monthly Price (only if payment method is selected and not cash)
                    if (cubit.paymentMethodValue != null &&
                        cubit.paymentMethodValue!.isNotEmpty &&
                        cubit.paymentMethodValue != 'Cash Payment') ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: CustomDropdown(
                              key: ValueKey(
                                'monthlyPriceAsking_${cubit.monthlyPriceAsking}',
                              ),
                              selectedValue: cubit.monthlyPriceAsking,
                              label: S.of(context).monthlyPrice,
                              options: PostFormConstants.monthlyPriceList,
                              onChanged: (value) =>
                                  cubit.updateMonthlyPriceAsking(value),
                            ),
                          ),
                          if (cubit.monthlyPriceAsking == 'Typing...' ||
                              cubit.monthlyPriceAsking == 'Add price' ||
                              cubit.monthlyPriceAsking == 'Add Price') ...[
                            horizontalSpace(8),
                            Expanded(
                              flex: 1,
                              child: AppTextFormField(
                                hintText: S.of(context).amountHint,
                                controller: cubit.monthlyPriceNumberController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  ThousandsSeparatorInputFormatter(),
                                ],
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return S
                                        .of(context)
                                        .pleaseEnterMonthlyPrice;
                                  }
                                  return null;
                                },
                                onChange: (value) => cubit.updateMonthlyPrice(
                                  value.replaceAll(',', ''),
                                ),
                              ),
                            ),
                          ] else if (monthlyAskingNorm ==
                              S.of(context).askUsLowercase) ...[
                            horizontalSpace(8),
                            Expanded(
                              flex: 1,
                              child: Container(
                                height: 50.h,
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: ColorsManager.moreLightGray(context),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: ColorsManager.lighterGray(
                                      context,
                                    ).withAlpha(255),
                                    width: 1.3,
                                  ),
                                ),
                                child: Text(
                                  S.of(context).askUsLowercase,
                                  style: TextStyles.font14LightGrayRegular(
                                    context,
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

                  // 2. UAE Price
                  if (widget.config['uaePrice'] == true) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: CustomDropdown(
                            key: ValueKey(
                              'sellingPriceAsking_${cubit.sellingPriceAsking}',
                            ),
                            selectedValue: cubit.sellingPriceAsking,
                            label: S.of(context).uaePrice,
                            options: PostFormConstants.sellingPriceList,
                            optionLabelBuilder: _priceOptionLabel,
                            onChanged: (value) =>
                                cubit.updateSellingPriceAsking(value),
                          ),
                        ),
                        if (cubit.sellingPriceAsking == 'Typing...' ||
                            cubit.sellingPriceAsking == 'Add price' ||
                            cubit.sellingPriceAsking == 'Add Price') ...[
                          horizontalSpace(8),
                          Expanded(
                            flex: 1,
                            child: AppTextFormField(
                              hintText: S.of(context).amountHint,
                              controller: cubit.sellingPriceNumberController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                ThousandsSeparatorInputFormatter(),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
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

                  // 3. Current Bid
                  if (widget.config['currentBid'] == true) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: CustomDropdown(
                            key: ValueKey(
                              'currentBidOption_${cubit.sellingPriceAsking}',
                            ),
                            selectedValue: currentBidAskingNorm,
                            label: S.of(context).currentBid,
                            options: PostFormConstants.nonCashPriceOptions,
                            onChanged: (value) =>
                                cubit.updateSellingPriceAsking(value),
                          ),
                        ),
                        if (currentBidAskingNorm == S.of(context).addPrice) ...[
                          horizontalSpace(8),
                          Expanded(
                            flex: 1,
                            child: AppTextFormField(
                              hintText: S.of(context).amountHint,
                              controller: cubit.sellingPriceNumberController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                ThousandsSeparatorInputFormatter(),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return S
                                      .of(context)
                                      .pleaseEnterCurrentBidAmount;
                                }
                                return null;
                              },
                              onChange: (value) => cubit.updateSellingPrice(
                                value.replaceAll(',', ''),
                              ),
                            ),
                          ),
                        ] else if (currentBidAskingNorm ==
                            S.of(context).askUsLowercase) ...[
                          horizontalSpace(8),
                          Expanded(
                            flex: 1,
                            child: Container(
                              height: 50.h,
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: ColorsManager.moreLightGray(context),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: ColorsManager.lighterGray(
                                    context,
                                  ).withAlpha(255),
                                  width: 1.3,
                                ),
                              ),
                              child: Text(
                                S.of(context).askUsLowercase,
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    verticalSpace(6),
                  ],

                  // 4. Daily Price
                  if (widget.config['dailyPrice'] == true) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: CustomDropdown(
                            key: ValueKey(
                              'dailyPriceAsking_${cubit.monthlyPriceAsking}',
                            ),
                            selectedValue: monthlyAskingNorm,
                            label: S.of(context).dailyPrice,
                            options: PostFormConstants.nonCashPriceOptions,
                            onChanged: (value) =>
                                cubit.updateMonthlyPriceAsking(value),
                          ),
                        ),
                        if (monthlyAskingNorm == S.of(context).addPrice) ...[
                          horizontalSpace(8),
                          Expanded(
                            flex: 1,
                            child: AppTextFormField(
                              hintText: S.of(context).amountHint,
                              controller: cubit.monthlyPriceNumberController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                ThousandsSeparatorInputFormatter(),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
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
                              height: 50.h,
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: ColorsManager.moreLightGray(context),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: ColorsManager.lighterGray(
                                    context,
                                  ).withAlpha(255),
                                  width: 1.3,
                                ),
                              ),
                              child: Text(
                                S.of(context).askUsLowercase,
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    verticalSpace(6),
                  ],

                  // 5. Rent Type
                  if (widget.config['rentType'] == true) ...[
                    CustomDropdown(
                      selectedValue: cubit.rentTypeValue,
                      label: S.of(context).rentType,
                      options: PostFormConstants.rentTypeList,
                      onChanged: (value) {
                        cubit.updateRentTypeValue(value);
                      },
                    ),
                    verticalSpace(6),
                    if (cubit.rentTypeValue != null &&
                        cubit.rentTypeValue!.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: CustomDropdown(
                              key: ValueKey(
                                'rentTypePriceAsking_${cubit.rentTypePriceAsking}',
                              ),
                              selectedValue: cubit.rentTypePriceAsking,
                              label: S
                                  .of(context)
                                  .rentTypePriceLabel(
                                    cubit.rentTypeValue ?? '',
                                  ),
                              options: PostFormConstants.monthlyPriceList,
                              optionLabelBuilder: _priceOptionLabel,
                              onChanged: (value) =>
                                  cubit.updateRentTypePriceAsking(value),
                            ),
                          ),
                          if (cubit.rentTypePriceAsking == 'Typing...' ||
                              cubit.rentTypePriceAsking == 'Add price' ||
                              cubit.rentTypePriceAsking == 'Add Price') ...[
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
                                    return S.of(context).pleaseEnterAmount;
                                  }
                                  return null;
                                },
                                onChange: (value) =>
                                    cubit.updateRentTypePriceValue(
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
                                height: 50.h,
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: ColorsManager.moreLightGray(context),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: ColorsManager.lighterGray(
                                      context,
                                    ).withAlpha(255),
                                    width: 1.3,
                                  ),
                                ),
                                child: Text(
                                  S.of(context).askUsLowercase,
                                  style: TextStyles.font14LightGrayRegular(
                                    context,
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

                  // 6. Export Price
                  if ((cubit.sellingCountryValue == 'Selling To Export only' ||
                          cubit.sellingCountryValue ==
                              'UAE & Export Selling') &&
                      cubit.isExport == true) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: CustomDropdown(
                            key: ValueKey(
                              'exportPriceAsking_${cubit.exportPriceAsking}',
                            ),
                            selectedValue: cubit.exportPriceAsking,
                            label: S.of(context).exportPrice,
                            options: PostFormConstants.sellingPriceList,
                            optionLabelBuilder: _priceOptionLabel,
                            onChanged: (value) =>
                                cubit.updateExportPriceAsking(value),
                          ),
                        ),
                        if (cubit.exportPriceAsking == 'Typing...' ||
                            cubit.exportPriceAsking == 'Add price' ||
                            cubit.exportPriceAsking == 'Add Price') ...[
                          horizontalSpace(8),
                          Expanded(
                            flex: 1,
                            child: AppTextFormField(
                              hintText: S.of(context).amountHint,
                              controller: cubit.exportPriceNumberController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                ThousandsSeparatorInputFormatter(),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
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
      },
    );
  }
}
