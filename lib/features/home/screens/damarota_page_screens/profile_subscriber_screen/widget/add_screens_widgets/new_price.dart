import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';

import '../../../../../../../core/helpers/app_regs.dart';
import '../../../../../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../../../../../core/helpers/post_form_value_translator.dart';
import '../../../../../../../core/helpers/spacing.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../../core/widgets/MultiCountrySelectionBottomSheet.dart';
import '../../../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../../../core/widgets/drop_down_button_list.dart';
import '../../../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../../edit_post/cuibt/edit_post_cuibt.dart';
import '../../../../../../filtering_sorting/cubit/sorrting_cubit.dart';
import '../../../../../../filtering_sorting/sort_filter_variable.dart';
import '../../../../../../posts/variable/add&update.dart';
import '../../add_screen/cubit/add_post_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';

class NewPrice extends StatefulWidget {
  const NewPrice({
    super.key,
    this.isAdd = false,
    this.isEdit,
    this.isrental = false,
  });
  final bool isAdd;
  final bool? isEdit;
  final bool? isrental;

  @override
  State<NewPrice> createState() => _NewPriceState();
}

class _NewPriceState extends State<NewPrice> {
  String? _asking1;
  String? _asking2;

  bool _showMonthlyPrice = false;
  bool _showExportFields = false;
  List<String> _exportCountries = [];
  final TextEditingController _exportPriceController = TextEditingController();
  String? _exportAsking;
  bool _showExportPriceField = false;
  List<String> _selectedSubscriberTypes = [];
  List<String> _selectedSubscriberCities = [];
  String RentT = '';

  String addSpace(String value) {
    switch (value) {
      case "SellingInUAEonly":
        return "Selling In UAE only";
      case "SellingToExportonly":
        return "Selling To Export only";
      case "UAE&ExportSelling":
        return "UAE & Export Selling";
      case "UAEAgentWarranty":
        return "UAE Agent Warranty";
      case "CertifiedWarranty":
        return "Certified Warranty";
      case "SellerWarrantyUntilRegistration":
        return "Seller Warranty Until Registration";
      case "SellerWarrantyUntilDelivery":
        return "Seller Warranty Until Delivery";
      default:
        return value;
    }
  }

  void _updateMonthlyPriceVisibility(String? selectedPaymentMethod) {
    setState(() {
      _showMonthlyPrice =
          selectedPaymentMethod != null &&
              selectedPaymentMethod.contains('Bank') ||
          selectedPaymentMethod == 'Personal Cheques' ||
          selectedPaymentMethod == "PersonalCheques";
      sortIsRent = _showMonthlyPrice;
    });
  }

  void _updateExportFieldsVisibility(String? selectedSellingCountry) {
    setState(() {
      _showExportFields =
          selectedSellingCountry != null &&
          selectedSellingCountry.contains('Export');
      sortIsExport = _showExportFields;
      isexport = _showExportFields;
    });
  }

  /// Filter and sort countries to show Arab countries first
  List<Country> _getFilteredCountries() {
    const arabCountryCodes = [
      'AE',
      'SA',
      'EG',
      'IQ',
      'JO',
      'LB',
      'LY',
      'MA',
      'OM',
      'QA',
      'SY',
      'TN',
      'YE',
      'DZ',
      'BH',
      'KW',
      'MR',
      'PS',
      'SD',
      'SO',
      'DJ',
      'KM',
    ];

    const allCountries = countries;

    final uaeCountry = allCountries.firstWhere(
      (country) => country.code == 'AE',
    );
    final otherArabCountries = allCountries
        .where(
          (country) =>
              arabCountryCodes.contains(country.code) && country.code != 'AE',
        )
        .toList();
    final nonArabCountries = allCountries
        .where((country) => !arabCountryCodes.contains(country.code))
        .toList();

    return [uaeCountry, ...otherArabCountries, ...nonArabCountries];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.isEdit == true) {
        final editPostCubit = EditPostCubit.get(context);
        if (editPostCubit != null) {
          setState(() {
            _exportAsking = editPostCubit.exportPriceAsking;
            priceForExporAsking = editPostCubit.exportPriceAsking;
            priceForExportValue = editPostCubit.ExportpriceValue;
            _showExportPriceField = (_exportAsking == "Typing...");

            if (priceForExportValue != null &&
                priceForExportValue!.isNotEmpty) {
              _exportPriceController.text = priceForExportValue!;
            }

            _asking1 = editPostCubit.sellingPriceAsking;
            _asking2 = editPostCubit.monthlyPriceAsking;
            warrantyValue = editPostCubit.warrantyValue;
            sellingCountryValue = editPostCubit.sellingCountryValue;
            paymentMethodValue = editPostCubit.PaymentMethodValue;
            sellingPriceAsking = editPostCubit.sellingPriceAsking;
            sellingPriceValue = editPostCubit.sellingPriceValue;
            monthlyPriceAsking = editPostCubit.monthlyPriceAsking;
            monthlyPriceValue = editPostCubit.monthlyPriceValue;
            exportToValue = editPostCubit.exportTo ?? [];
            locationValue = editPostCubit.locationValue;
            isexport = editPostCubit.isExport ?? false;

            sellingPriceNumberController = TextEditingController(
              text: editPostCubit.sellingPriceValue ?? '',
            );

            monthlyPriceNumberController = TextEditingController(
              text: editPostCubit.monthlyPriceValue ?? '',
            );
            locationValueController = TextEditingController(
              text: editPostCubit.locationValue ?? '',
            );

            _updateMonthlyPriceVisibility(paymentMethodValue);
            _updateExportFieldsVisibility(sellingCountryValue);
          });
        }
      }

      if (sortSubscriberType != null) {
        _selectedSubscriberTypes = List.from(sortSubscriberType!);
      }
      if (sortSubscriberCity != null) {
        _selectedSubscriberCities = List.from(sortSubscriberCity!);
      }

      if (exportToValue != null && exportToValue is List<String>) {
        _exportCountries = List<String>.from(exportToValue as List<String>);
        sortExportTo = _exportCountries;
      }

      if (priceForExportValue != null) {
        _exportPriceController.text = priceForExportValue!;
      }

      if (widget.isAdd || widget.isEdit == true) {
        if (warrantyValue != null) {
          sortWarranty = [warrantyValue!];
        }

        if (sellingCountryValue != null) {
          sortSellingUAEOnly = sellingCountryValue == 'UAE Only'
              ? ['Yes']
              : ['No'];
        }

        if (paymentMethodValue != null) {
          sortRentType = [paymentMethodValue!];
        }

        if (sellingPriceNumberController?.text != null &&
            sellingPriceNumberController!.text.isNotEmpty) {
          try {
            String numericValue = sellingPriceNumberController!.text.replaceAll(
              ',',
              '',
            );
            sortTypingNumber = double.parse(numericValue);
          } catch (e) {
            print('Error parsing selling price: $e');
          }
        }

        if (monthlyPriceNumberController?.text != null &&
            monthlyPriceNumberController!.text.isNotEmpty) {
          try {
            String numericValue = monthlyPriceNumberController!.text.replaceAll(
              ',',
              '',
            );
            sortTypingNumber = double.parse(numericValue);
          } catch (e) {
            print('Error parsing monthly price: $e');
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _exportPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    SortingCubits sortCubit = SortingCubits.get(context);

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
                S.of(context).highlightsInformationLabel,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(12),
              if (!widget.isrental!) ...[
                /// Warranty Information
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: warrantyValue,
                        label: S.of(context).warrantyLabel,
                        options: cubit.warrantyList,
                        optionLabelBuilder: (ctx, v) =>
                            PostFormValueTranslator.translate(ctx, v),
                        onChanged: (value) {
                          setState(() {
                            String convertedValue = addSpace(value ?? '');
                            warrantyValue = addSpace(value ?? '');
                            sortWarranty = [warrantyValue!];
                          });
                          EditPostCubit.get(context)?.updateWarranty(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: S.of(context).warrantyLabel,
                            options: sortCubit.warrantyList,
                            selectedValues: sortWarranty ?? [],
                            optionLabelBuilder: (ctx, v) =>
                                PostFormValueTranslator.translate(ctx, v),
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortWarranty = selected;
                              });
                              sortCubit.sortFilterAllField();
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                S.of(context).warrantyLabel,
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortWarranty!.isEmpty
                                    ? S.of(context).selectOptionsLabel
                                    : S
                                          .of(context)
                                          .selectedCountLabel(
                                            (sortWarranty!.contains('All')
                                                    ? sortCubit
                                                              .warrantyList
                                                              .length -
                                                          1
                                                    : sortWarranty!.length)
                                                .toString(),
                                          ),
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                verticalSpace(8),

                // /Location
                widget.isAdd
                    ? DropdownButtonFormField<String>(
                        value: locationValueController!.text.isNotEmpty
                            ? locationValue
                            : null,
                        onChanged: (String? newValue) {
                          locationValueController!.text = newValue ?? '';
                          EditPostCubit.get(
                            context,
                          )?.updatelocationValue(newValue);
                          AddPostCubit.get(
                            context,
                          )?.updatelocationValue(newValue);
                        },
                        items: cubit.locationList.map<DropdownMenuItem<String>>(
                          (String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                PostFormValueTranslator.translate(
                                  context,
                                  value,
                                ),
                              ),
                            );
                          },
                        ).toList(),
                        style: TextStyles.font14DarkBlueMedium(context),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: ColorsManager.deepGold(context),
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(7.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(7.0),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(7.0),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(7.0),
                          ),
                          labelStyle: TextStyles.font14LightGrayRegular(
                            context,
                          ),
                          labelText: S.of(context).cityMotorLabel,
                          fillColor: ColorsManager.moreLightGray(context),
                          filled: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return S.of(context).pleaseSelectCity;
                          }
                          return null;
                        },
                      )
                    : const SizedBox(),

                widget.isAdd ? verticalSpace(8) : const SizedBox(),

                /// Selling Country Information
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: sellingCountryValue,
                        label: S.of(context).sellingCountryLabel,
                        options: cubit.sellingCountryList,
                        optionLabelBuilder: (ctx, v) =>
                            PostFormValueTranslator.translate(ctx, v),
                        onChanged: (value) {
                          setState(() {
                            String convertedValue = addSpace(value ?? '');
                            String finalValue =
                                cubit.sellingCountryList.contains(
                                  convertedValue,
                                )
                                ? convertedValue
                                : (value ?? '');

                            sellingCountryValue = finalValue;
                            _updateExportFieldsVisibility(finalValue);
                            sortSellingUAEOnly =
                                sellingCountryValue == 'UAE Only'
                                ? ['Yes']
                                : ['No'];

                            isexport =
                                sellingCountryValue ==
                                    "Selling To Export only" ||
                                sellingCountryValue == "UAE & Export Selling";
                          });
                          if (!isexport! ||
                              sellingCountryValue == "Selling In UAE only") {
                            EditPostCubit.get(context)?.updateExportPrice("0");
                            EditPostCubit.get(context)?.updateExportTo([]);
                          }
                          EditPostCubit.get(
                            context,
                          )?.updateSellingCountry(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: S.of(context).sellingCountryLabel,
                            options: sortCubit.sellingCountryList,
                            selectedValues: sortSellingCountry ?? [],
                            optionLabelBuilder: (ctx, v) =>
                                PostFormValueTranslator.translate(ctx, v),
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortSellingCountry = selected;
                                _showExportFields = selected.any(
                                  (item) => item.contains('Export'),
                                );
                                sortSellingUAEOnly =
                                    selected.contains('UAE Only')
                                    ? ['Yes']
                                    : ['No'];
                                sortIsExport = _showExportFields;
                              });
                              sortCubit.sortFilterAllField();
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                S.of(context).sellingCountryLabel,
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortSellingCountry == null ||
                                        sortSellingCountry!.isEmpty
                                    ? S.of(context).selectOptionsLabel
                                    : S
                                          .of(context)
                                          .selectedCountLabel(
                                            (sortSellingCountry!.contains('All')
                                                    ? sortCubit
                                                              .sellingCountryList
                                                              .length -
                                                          1
                                                    : sortSellingCountry!
                                                          .length)
                                                .toString(),
                                          ),
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                if (_showExportFields)
                  InkWell(
                    onTap: () {
                      _showMultiCountrySelectionSheet(
                        context: context,
                        allCountries: _getFilteredCountries(),
                        selectedCountries: _exportCountries,
                        onConfirm: (selected) {
                          setState(() {
                            _exportCountries = selected;
                            if (widget.isAdd) exportToValue = selected;
                            if (!widget.isAdd) sortExportTo = selected;
                          });
                          if (!widget.isAdd) sortCubit.sortFilterAllField();
                          EditPostCubit.get(context)?.updateExportTo(selected);
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: ColorsManager.moreLightGray(context),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: ColorsManager.deepGold(context),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            S.of(context).exportToSelectCountriesLabel,
                            style: TextStyles.font14LightGrayRegular(context),
                          ),
                          const Spacer(),
                          Text(
                            _exportCountries.isEmpty
                                ? S.of(context).selectOptionsLabel
                                : S
                                      .of(context)
                                      .selectedCountLabel(
                                        _exportCountries.length.toString(),
                                      ),
                            style: TextStyles.font14GrayRegular(context),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                verticalSpace(8),

                /// Payment Method
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: paymentMethodValue,
                        label: S.of(context).paymentMethod,
                        options: cubit.PaymentMethodList,
                        optionLabelBuilder: (ctx, v) =>
                            PostFormValueTranslator.translate(ctx, v),
                        onChanged: (value) {
                          setState(() {
                            paymentMethodValue = value!;
                            _updateMonthlyPriceVisibility(value);
                            sortRentType = [paymentMethodValue!];
                          });
                          EditPostCubit.get(
                            context,
                          )?.updatePaymentMethod(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: S.of(context).paymentMethod,
                            options: sortCubit.PaymentMethodList,
                            selectedValues: sortpaymentmethod ?? [],
                            optionLabelBuilder: (ctx, v) =>
                                PostFormValueTranslator.translate(ctx, v),
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortpaymentmethod = selected;
                              });
                              sortCubit.sortFilterAllField();
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                S.of(context).paymentMethod,
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortpaymentmethod == null ||
                                        sortpaymentmethod!.isEmpty
                                    ? S.of(context).selectOptionsLabel
                                    : S
                                          .of(context)
                                          .selectedCountLabel(
                                            (sortpaymentmethod!.contains('All')
                                                    ? sortCubit
                                                              .PaymentMethodList
                                                              .length -
                                                          1
                                                    : sortpaymentmethod!.length)
                                                .toString(),
                                          ),
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                if (widget.isAdd) ...[
                  verticalSpace(8),
                  Text(
                    S.of(context).priceInformation,
                    style: TextStyles.font14BlackBold(context),
                  ),
                  verticalSpace(8),
                ],

                /// Selling Price
                if (widget.isAdd)
                  CustomDropdown(
                    selectedValue: _asking1,
                    label: S.of(context).uaePrice,
                    options: cubit.SellingPricelist,
                    optionLabelBuilder: (ctx, v) =>
                        PostFormValueTranslator.translate(ctx, v),
                    onChanged: (value) {
                      setState(() {
                        _asking1 = value;
                        sellingPriceAsking = value;

                        if (value != null) {
                          AddPostCubit.get(
                            context,
                          )?.updatesellingPriceAsking(value);
                          EditPostCubit.get(
                            context,
                          )?.updatesellingPriceAsking(value);
                        }

                        if (value != "Typing...") {
                          sellingPriceNumberController?.clear();
                          sortTypingNumber = null;
                        }
                      });
                    },
                  ),

                _asking1 == "Typing..." && widget.isAdd
                    ? AppTextFormField(
                        hintText: S.of(context).uaePriceNumberHint,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            final formattedValue = _formatNumberWithCommas(
                              newValue.text,
                            );
                            return TextEditingValue(
                              text: formattedValue,
                              selection: TextSelection.collapsed(
                                offset: formattedValue.length,
                              ),
                            );
                          }),
                        ],
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              !AppRegex.hasNumber(value)) {
                            return S.of(context).pleaseEnterValidPrice;
                          }
                          return null;
                        },
                        controller: sellingPriceNumberController,
                        onChange: (v) {
                          try {
                            String numericValue = v.replaceAll(',', '');
                            sortTypingNumber = double.parse(numericValue);
                            sellingPriceValue = numericValue;
                            if (v != null) {
                              AddPostCubit.get(
                                context,
                              )?.updateSellingPrice(numericValue);
                              EditPostCubit.get(
                                context,
                              )?.updateSellingPrice(numericValue);
                            }
                          } catch (e) {
                            print('Error parsing selling price: $e');
                            sortTypingNumber = null;
                          }
                        },
                      )
                    : Container(),

                /// Show Monthly Price only if Payment Method contains "Bank"
                if (_showMonthlyPrice)
                  Column(
                    children: [
                      verticalSpace(8),
                      widget.isAdd
                          ? CustomDropdown(
                              selectedValue: _asking2,
                              label: S.of(context).monthlyPrice,
                              options: cubit.SellingPricelist,
                              optionLabelBuilder: (ctx, v) =>
                                  PostFormValueTranslator.translate(ctx, v),
                              onChanged: (value) {
                                setState(() {
                                  _asking2 = value;
                                  monthlyPriceAsking = value;
                                  if (value != null) {
                                    AddPostCubit.get(
                                      context,
                                    )?.updatemonthlyPriceAsking(value);
                                    EditPostCubit.get(
                                      context,
                                    )?.updatemonthlyPriceAsking(value);
                                  }

                                  if (value != "Typing...") {
                                    monthlyPriceNumberController?.clear();
                                    sortTypingNumber = null;
                                  }
                                });
                              },
                            )
                          : InkWell(
                              onTap: () {
                                showMultiSelectBottomSheet(
                                  context: context,
                                  label: S.of(context).monthlyPrice,
                                  options: sortCubit.SellingPricelist,
                                  selectedValues: sortMonthlyPrice ?? [],
                                  optionLabelBuilder: (ctx, v) =>
                                      PostFormValueTranslator.translate(ctx, v),
                                  onChanged: (List<String> selected) {
                                    setState(() {
                                      sortMonthlyPrice = selected;
                                    });
                                    sortCubit.sortFilterAllField();
                                  },
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 12.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorsManager.moreLightGray(context),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: ColorsManager.lighterGray(context),
                                    width: 1.3,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      S.of(context).monthlyPrice,
                                      style: TextStyles.font14LightGrayRegular(
                                        context,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      sortMonthlyPrice == null ||
                                              sortMonthlyPrice!.isEmpty
                                          ? S.of(context).selectOptionsLabel
                                          : S
                                                .of(context)
                                                .selectedCountLabel(
                                                  (sortMonthlyPrice!.contains(
                                                            'All',
                                                          )
                                                          ? sortCubit
                                                                    .SellingPricelist
                                                                    .length -
                                                                1
                                                          : sortMonthlyPrice!
                                                                .length)
                                                      .toString(),
                                                ),
                                      style: TextStyles.font14GrayRegular(
                                        context,
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              ),
                            ),
                      verticalSpace(8),
                      if (_asking2 == "Typing..." && widget.isAdd)
                        AppTextFormField(
                          hintText: S.of(context).monthlyPriceNumberHint,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final formattedValue = _formatNumberWithCommas(
                                newValue.text,
                              );
                              return TextEditingValue(
                                text: formattedValue,
                                selection: TextSelection.collapsed(
                                  offset: formattedValue.length,
                                ),
                              );
                            }),
                          ],
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                !AppRegex.hasNumber(value)) {
                              return S.of(context).pleaseEnterValidPrice;
                            }
                            return null;
                          },
                          controller: monthlyPriceNumberController,
                          onChange: (v) {
                            try {
                              String numericValue = v.replaceAll(',', '');
                              sortTypingNumber = double.parse(numericValue);
                              monthlyPriceValue = numericValue;
                              if (v != null) {
                                AddPostCubit.get(
                                  context,
                                )?.updateMonthlyPrice(numericValue);
                                EditPostCubit.get(
                                  context,
                                )?.updateMonthlyPrice(numericValue);
                              }
                            } catch (e) {
                              print('Error parsing monthly price: $e');
                              sortTypingNumber = null;
                            }
                          },
                        ),
                    ],
                  ),

                if (_showExportFields)
                  Column(
                    children: [
                      CustomDropdown(
                        selectedValue: _exportAsking,
                        label: S.of(context).exportPrice,
                        options: cubit.exportPricelist,
                        optionLabelBuilder: (ctx, v) =>
                            PostFormValueTranslator.translate(ctx, v),
                        onChanged: (value) {
                          setState(() {
                            _exportAsking = value;
                            _showExportPriceField = value == "Typing...";
                            if (value != null) {
                              AddPostCubit.get(
                                context,
                              )?.updateexportPriceAsking(value);
                              EditPostCubit.get(
                                context,
                              )?.updateexportPriceAsking(value);
                            }

                            if (value == "Asking...") {
                              _exportPriceController.clear();
                              priceForExportValue = null;
                              AddPostCubit.get(context)?.updateExportPrice("0");
                              EditPostCubit.get(
                                context,
                              )?.updateExportPrice("0");
                            }
                          });
                        },
                      ),
                      if (_showExportPriceField)
                        AppTextFormField(
                          hintText: S.of(context).exportPriceNumberHint,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final formattedValue = _formatNumberWithCommas(
                                newValue.text,
                              );
                              return TextEditingValue(
                                text: formattedValue,
                                selection: TextSelection.collapsed(
                                  offset: formattedValue.length,
                                ),
                              );
                            }),
                          ],
                          validator: (value) {
                            if (_exportAsking == "Typing..." &&
                                (value == null || value.isEmpty)) {
                              return S.of(context).pleaseEnterValidExportPrice;
                            }
                            return null;
                          },
                          controller: _exportPriceController,
                          onChange: (v) {
                            String numericValue = v.replaceAll(',', '');
                            priceForExportValue = v;
                            if (v != null) {
                              if (!widget.isAdd) {
                                sortexportprice = double.tryParse(v);
                                sortCubit.sortFilterAllField();
                              }
                              AddPostCubit.get(
                                context,
                              )?.updateExportPrice(numericValue);
                              EditPostCubit.get(
                                context,
                              )?.updateExportPrice(numericValue);
                            } else {
                              priceForExportValue = null;
                              AddPostCubit.get(
                                context,
                              )?.updateExportPrice(null);
                              EditPostCubit.get(
                                context,
                              )?.updateExportPrice(null);
                            }
                          },
                        ),
                    ],
                  ),
              ],
              if (widget.isAdd && widget.isrental!) ...[
                DropdownButtonFormField<String>(
                  value: locationValueController!.text.isNotEmpty
                      ? locationValue
                      : null,
                  onChanged: (String? newValue) {
                    locationValueController!.text = newValue ?? '';
                    EditPostCubit.get(context)?.updatelocationValue(newValue);
                    AddPostCubit.get(context)?.updatelocationValue(newValue);
                  },
                  items: cubit.locationList.map<DropdownMenuItem<String>>((
                    String value,
                  ) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        PostFormValueTranslator.translate(context, value),
                      ),
                    );
                  }).toList(),
                  style: TextStyles.font14DarkBlueMedium(context),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ColorsManager.mainBlue(context),
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: ColorsManager.lighterGray(context),
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    labelStyle: TextStyles.font14LightGrayRegular(context),
                    labelText: S.of(context).locationMotorLabel,
                    fillColor: ColorsManager.moreLightGray(context),
                    filled: true,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return S.of(context).pleaseSelectCity;
                    }
                    return null;
                  },
                ),
                verticalSpace(8),
                Text(
                  S.of(context).priceInformation,
                  style: TextStyles.font14BlackBold(context),
                ),
                verticalSpace(8),
                Text(
                  S.of(context).dailyLabel,
                  style: TextStyles.font11_5BlackBold(context),
                ),
                verticalSpace(2),
                CustomDropdown(
                  selectedValue: _asking1,
                  label: S.of(context).dailyPrice,
                  options: cubit.SellingPricelist,
                  optionLabelBuilder: (ctx, v) =>
                      PostFormValueTranslator.translate(ctx, v),
                  onChanged: (value) {
                    setState(() {
                      _asking1 = value;
                      sellingPriceAsking = value;

                      if (value != null) {
                        AddPostCubit.get(
                          context,
                        )?.updatesellingPriceAsking(value);
                        EditPostCubit.get(
                          context,
                        )?.updatesellingPriceAsking(value);
                      }

                      if (value != "Typing...") {
                        sellingPriceNumberController?.clear();
                        sortTypingNumber = null;
                      }
                    });
                  },
                ),
                if (_asking1 == "Typing...")
                  AppTextFormField(
                    hintText: S.of(context).dailyPriceNumberHint,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        final formattedValue = _formatNumberWithCommas(
                          newValue.text,
                        );
                        return TextEditingValue(
                          text: formattedValue,
                          selection: TextSelection.collapsed(
                            offset: formattedValue.length,
                          ),
                        );
                      }),
                    ],
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          !AppRegex.hasNumber(value)) {
                        return S.of(context).pleaseEnterValidPrice;
                      }
                      return null;
                    },
                    controller: sellingPriceNumberController,
                    onChange: (v) {
                      try {
                        String numericValue = v.replaceAll(',', '');
                        sortTypingNumber = double.parse(numericValue);
                        sellingPriceValue = numericValue;
                        if (v != null) {
                          AddPostCubit.get(
                            context,
                          )?.updateSellingPrice(numericValue);
                          EditPostCubit.get(
                            context,
                          )?.updateSellingPrice(numericValue);
                        }
                      } catch (e) {
                        print('Error parsingRent price: $e');
                        sortTypingNumber = null;
                      }
                    },
                  ),
                verticalSpace(2),
                CustomDropdown(
                  selectedValue: paymentMethodValue,
                  label: S.of(context).rentType,
                  options: cubit.rentTypelist,
                  optionLabelBuilder: (ctx, v) =>
                      PostFormValueTranslator.translate(ctx, v),
                  onChanged: (value) {
                    setState(() {});
                    AddPostCubit.get(context)?.updatrentTypeValue(value);
                    RentT = value!;
                  },
                ),
                verticalSpace(2),
                if (RentT != null && RentT != '')
                  Column(
                    children: [
                      verticalSpace(5),
                      CustomDropdown(
                        selectedValue: _asking2,
                        label: S
                            .of(context)
                            .rentTypePriceLabel(
                              PostFormValueTranslator.translate(context, RentT),
                            ),
                        options: cubit.SellingPricelist,
                        optionLabelBuilder: (ctx, v) =>
                            PostFormValueTranslator.translate(ctx, v),
                        onChanged: (value) {
                          setState(() {
                            _asking2 = value;
                            monthlyPriceAsking = value;
                            if (value != null) {
                              AddPostCubit.get(
                                context,
                              )?.updatemonthlyPriceAsking(value);
                              EditPostCubit.get(
                                context,
                              )?.updatemonthlyPriceAsking(value);
                            }

                            if (value != "Typing...") {
                              monthlyPriceNumberController?.clear();
                              sortTypingNumber = null;
                            }
                          });
                        },
                      ),
                      verticalSpace(5),
                      if (_asking2 == "Typing..." && widget.isAdd)
                        AppTextFormField(
                          hintText: S
                              .of(context)
                              .rentTypePriceNumberHint(
                                PostFormValueTranslator.translate(
                                  context,
                                  RentT,
                                ),
                              ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final formattedValue = _formatNumberWithCommas(
                                newValue.text,
                              );
                              return TextEditingValue(
                                text: formattedValue,
                                selection: TextSelection.collapsed(
                                  offset: formattedValue.length,
                                ),
                              );
                            }),
                          ],
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                !AppRegex.hasNumber(value)) {
                              return S.of(context).pleaseEnterValidPrice;
                            }
                            return null;
                          },
                          controller: monthlyPriceNumberController,
                          onChange: (v) {
                            try {
                              String numericValue = v.replaceAll(',', '');
                              sortTypingNumber = double.parse(numericValue);
                              monthlyPriceValue = numericValue;
                              if (v != null) {
                                AddPostCubit.get(
                                  context,
                                )?.updateMonthlyPrice(numericValue);
                                EditPostCubit.get(
                                  context,
                                )?.updateMonthlyPrice(numericValue);
                              }
                            } catch (e) {
                              print('Error parsing $RentT price: $e');
                              sortTypingNumber = null;
                            }
                          },
                        ),
                    ],
                  ),
              ],
              if (!widget.isAdd && widget.isrental!)
                InkWell(
                  onTap: () {
                    showMultiSelectBottomSheet(
                      context: context,
                      label: S.of(context).rentType,
                      options: sortCubit.rentTypelist,
                      selectedValues: sortRentType ?? [],
                      optionLabelBuilder: (ctx, v) =>
                          PostFormValueTranslator.translate(ctx, v),
                      onChanged: (List<String> selected) {
                        setState(() {
                          sortRentType = selected;
                        });
                        sortCubit.sortFilterAllField();
                      },
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.moreLightGray(context),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: ColorsManager.lighterGray(context),
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          S.of(context).rentType,
                          style: TextStyles.font14LightGrayRegular(context),
                        ),
                        const Spacer(),
                        Text(
                          sortpaymentmethod == null ||
                                  sortpaymentmethod!.isEmpty
                              ? S.of(context).selectOptionsLabel
                              : S
                                    .of(context)
                                    .selectedCountLabel(
                                      (sortRentType!.contains('All')
                                              ? sortCubit.rentTypelist.length -
                                                    1
                                              : sortRentType!.length)
                                          .toString(),
                                    ),
                          style: TextStyles.font14GrayRegular(context),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              verticalSpace(8),
            ],
          ),
        ),
      ),
    );
  }

  void _showMultiCountrySelectionSheet({
    required BuildContext context,
    required List<Country> allCountries,
    required List<String> selectedCountries,
    required Function(List<String>) onConfirm,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return MultiCountrySelectionBottomSheet(
          allCountries: allCountries,
          selectedCountries: selectedCountries,
          onConfirm: onConfirm,
        );
      },
    );
  }

  String _formatNumberWithCommas(String value) {
    if (value.isEmpty) return value;
    final number = int.tryParse(value.replaceAll(',', '')) ?? 0;
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
