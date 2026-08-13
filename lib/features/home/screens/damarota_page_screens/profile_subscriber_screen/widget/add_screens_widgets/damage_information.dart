import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';

import '../../../../../../../core/helpers/app_regs.dart';
import '../../../../../../../core/helpers/multi_select_bottom_sheet.dart';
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

class DamagePrice extends StatefulWidget {
  const DamagePrice({super.key, this.isAdd = false});
  final bool isAdd;

  @override
  State<DamagePrice> createState() => _DamagePriceState();
}

class _DamagePriceState extends State<DamagePrice> {
  String? _asking1;
  bool _showExportFields = false;
  List<String> _exportCountries = [];
  final TextEditingController _exportPriceController = TextEditingController();

  String? _exportAsking;
  bool _showExportPriceField = false;

  List<String> _selectedSubscriberTypes = [];
  List<String> _selectedSubscriberCities = [];

  void _updateExportFieldsVisibility(String? selectedSellingCountry) {
    setState(() {
      _showExportFields = selectedSellingCountry != null &&
          selectedSellingCountry.contains('Export');
      // Set the sortIsExport value based on this field
      sortIsExport = _showExportFields;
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

    final uaeCountry =
        allCountries.firstWhere((country) => country.code == 'AE');
    final otherArabCountries = allCountries
        .where((country) =>
            arabCountryCodes.contains(country.code) && country.code != 'AE')
        .toList();
    final nonArabCountries = allCountries
        .where((country) => !arabCountryCodes.contains(country.code))
        .toList();

    return [uaeCountry, ...otherArabCountries, ...nonArabCountries];
  }

  @override
  void initState() {
    super.initState();
    if (sortSubscriberType != null) {
      _selectedSubscriberTypes = List.from(sortSubscriberType!);
    }
    if (sortSubscriberCity != null) {
      _selectedSubscriberCities = List.from(sortSubscriberCity!);
    }

    // Initialize from global value if available
    if (exportToValue != null && exportToValue is List<String>) {
      _exportCountries = List<String>.from(exportToValue as List<String>);
      sortExportTo = _exportCountries;
    }

    // Set initial visibility states
    _updateExportFieldsVisibility(sellingCountryValue);

    // Set initial price from controller if available
    if (priceForExportValue != null) {
      _exportPriceController.text = priceForExportValue!;
    }

    // Initialize sort values from existing values
    if (primaryValues.isNotEmpty) {
      sortPrimaryDamage = List<String>.from(primaryValues);
    }

    if (secondaryValue.isNotEmpty) {
      sortSecondaryDamage = List<String>.from(secondaryValue);
    }

    if (loseTypeValue != null) {
      sortLossType = [loseTypeValue!];
    }

    if (startValue != null) {
      sortStart = [startValue!];
    }

    if (saleValue != null) {
      sortSale = [saleValue!];
    }

    if (keysValue != null) {
      sortKeys = [keysValue!];
    }

    if (sellingPriceNumberController?.text != null &&
        sellingPriceNumberController!.text.isNotEmpty) {
      try {
        String numericValue =
            sellingPriceNumberController!.text.replaceAll(',', '');
        sortTypingNumber = double.parse(numericValue);
      } catch (e) {
        print('Error parsing selling price: $e');
      }
    }

    if (sellingCountryValue != null) {
      sortSellingUAEOnly = sellingCountryValue == 'UAE Only' ? ['Yes'] : ['No'];
    }
  }

  @override
  void dispose() {
    resetFilters();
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
              Text("Highlights Information",
                  style: TextStyles.font14BlackBold(context)),
              verticalSpace(12),

              /// Primary Damage Information
              widget.isAdd
                  ? MultipleDrobDown(
                      label: 'Primary Damages',
                      showSelectAll: true,
                      onChanged: (List<String> x) {
                        setState(() {
                          primaryValues = x;
                          sortPrimaryDamage = List<String>.from(x);
                        });
                      },
                      options: cubit.primaryList,
                      selectedValues: primaryValues,
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Primary Damages',
                          options: sortCubit.primaryList,
                          selectedValues: sortPrimaryDamage ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortPrimaryDamage = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Primary Damages',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortPrimaryDamage == null ||
                                      sortPrimaryDamage!.isEmpty
                                  ? 'Select Options'
                                  : '${sortPrimaryDamage!.contains('All') ? sortCubit.primaryList.length - 1 : sortPrimaryDamage!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
              verticalSpace(8),

              /// Secondary Damage Information
              widget.isAdd
                  ? MultipleDrobDown(
                      label: 'Secondary Damages',
                      showSelectAll: true,
                      onChanged: (List<String> x) {
                        setState(() {
                          secondaryValue = x;
                          sortSecondaryDamage = List<String>.from(x);
                        });
                      },
                      options: cubit.secondaryList,
                      selectedValues: secondaryValue,
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Secondary Damages',
                          options: sortCubit.secondaryList,
                          selectedValues: sortSecondaryDamage ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortSecondaryDamage = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Secondary Damages',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortSecondaryDamage == null ||
                                      sortSecondaryDamage!.isEmpty
                                  ? 'Select Options'
                                  : '${sortSecondaryDamage!.contains('All') ? sortCubit.secondaryList.length - 1 : sortSecondaryDamage!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
              verticalSpace(8),

              /// Loss Type Information
              widget.isAdd
                  ? CustomDropdown(
                      label: 'Loss Type',
                      onChanged: (value) {
                        setState(() {
                          loseTypeValue = value;
                          sortLossType = value != null ? [value] : [];
                        });
                      },
                      options: cubit.loseTypeList,
                      selectedValue: loseTypeValue,
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Loss Type',
                          options: sortCubit.loseTypeList,
                          selectedValues: sortLossType ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortLossType = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Loss Type',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortLossType == null || sortLossType!.isEmpty
                                  ? 'Select Options'
                                  : '${sortLossType!.contains('All') ? sortCubit.loseTypeList.length - 1 : sortLossType!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
              verticalSpace(8),

              /// Start Information
              widget.isAdd
                  ? CustomDropdown(
                      label: 'Start',
                      onChanged: (value) {
                        setState(() {
                          startValue = value;
                          sortStart = value != null ? [value] : [];
                        });
                      },
                      options: cubit.y_n,
                      selectedValue: startValue,
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Start',
                          options: sortCubit.y_n,
                          selectedValues: sortStart ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortStart = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Start',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortStart == null || sortStart!.isEmpty
                                  ? 'Select Options'
                                  : '${sortStart!.contains('All') ? sortCubit.y_n.length - 1 : sortStart!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
              verticalSpace(8),

              /// Sale DUC Information
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: saleValue,
                      label: 'Sale DUC',
                      options: cubit.y_n,
                      onChanged: (value) {
                        setState(() {
                          saleValue = value;
                          sortSale = value != null ? [value] : [];
                        });
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Sale DUC',
                          options: sortCubit.y_n,
                          selectedValues: sortSale ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortSale = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Sale DUC',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortSale == null || sortSale!.isEmpty
                                  ? 'Select Options'
                                  : '${sortSale!.contains('All') ? sortCubit.y_n.length - 1 : sortSale!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
              verticalSpace(8),

              /// Keys Information
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: keysValue,
                      label: 'Keys',
                      options: cubit.y_n,
                      onChanged: (value) {
                        setState(() {
                          keysValue = value;
                          sortKeys = value != null ? [value] : [];
                        });
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Keys',
                          options: sortCubit.y_n,
                          selectedValues: sortKeys ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortKeys = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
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
                              'Keys',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortKeys == null || sortKeys!.isEmpty
                                  ? 'Select Options'
                                  : '${sortKeys!.contains('All') ? sortCubit.y_n.length - 1 : sortKeys!.length} Selected',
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
                          ? cubit.locationValue
                          : null,
                      onChanged: (String? newValue) {
                        locationValueController!.text = newValue ?? '';
                        cubit.updatelocationValue(newValue);
                      },
                      items: cubit.locationList
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      style: TextStyles.font14DarkBlueMedium(context),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 12.h),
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
                        labelStyle: TextStyles.font14LightGrayRegular(context),
                        labelText: 'City motor',
                        fillColor: ColorsManager.moreLightGray(context),
                        filled: true,
                      ),
                    )
                  : const SizedBox(),
              widget.isAdd ? verticalSpace(8) : const SizedBox(),

              // /// Selling Country Information
              // if(widget.isAdd)
              //   CustomDropdown(
              //     selectedValue: sellingCountryValue,
              //     label: 'Selling Country',
              //     options: cubit.sellingCountryList,
              //     onChanged: (value) {
              //       setState(() {
              //         sellingCountryValue = value!;
              //         _updateExportFieldsVisibility(value);
              //         sortSellingUAEOnly = sellingCountryValue == 'UAE Only'
              //             ? ['Yes']
              //             : ['No'];
              //
              //         isexport = sellingCountryValue == "Selling To Export only" ||
              //             sellingCountryValue == "UAE & Export Selling";
              //         print("...........isexport..............${isexport}");
              //       });
              //       if (!isexport! || sellingCountryValue == "Selling In UAE only") {
              //         EditPostCubit.get(context)?.updateExportPrice("0");
              //         EditPostCubit.get(context)?.updateExportTo([]);
              //       }
              //       EditPostCubit.get(context)?.updateSellingCountry(value);
              //
              //     },
              //   ),
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: sellingCountryValue,
                      label: 'Selling Country',
                      options: cubit.sellingCountryList,
                      onChanged: (value) {
                        setState(() {
                          sellingCountryValue = value!;
                          _updateExportFieldsVisibility(value);
                          sortSellingUAEOnly = sellingCountryValue == 'UAE Only'
                              ? ['Yes']
                              : ['No'];

                          isexport =
                              sellingCountryValue == "Selling To Export only" ||
                                  sellingCountryValue == "UAE & Export Selling";
                          print("...........isexport..............${isexport}");
                        });
                        if (!isexport! ||
                            sellingCountryValue == "Selling In UAE only") {
                          EditPostCubit.get(context)?.updateExportPrice("0");
                          EditPostCubit.get(context)?.updateExportTo([]);
                        }
                        EditPostCubit.get(context)?.updateSellingCountry(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Selling Country',
                          options: sortCubit.sellingCountryList,
                          selectedValues: sortSellingCountry ?? [],
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortSellingCountry = selected;
                              _showExportFields = selected
                                  .any((item) => item.contains('Export'));
                              sortSellingUAEOnly = selected.contains('UAE Only')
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
                            horizontal: 16.w, vertical: 12.h),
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
                              'Selling Country',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortSellingCountry == null ||
                                      sortSellingCountry!.isEmpty
                                  ? 'Select Options'
                                  : '${sortSellingCountry!.contains('All') ? sortCubit.sellingCountryList.length - 1 : sortSellingCountry!.length} Selected',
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
                        //AddPostCubit.get(context)?.updateExportTo(selected);
                      },
                    );
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                          'Export To (Select Countries)',
                          style: TextStyles.font14LightGrayRegular(context),
                        ),
                        const Spacer(),
                        Text(
                          _exportCountries.isEmpty
                              ? 'Select Options'
                              : '${_exportCountries.length} Selected',
                          style: TextStyles.font14GrayRegular(context),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              verticalSpace(8),

              if (widget.isAdd) ...[
                verticalSpace(8),
                Text("Price Information",
                    style: TextStyles.font14BlackBold(context)),
                verticalSpace(8),
              ],

              /// Selling Price Information
              if (widget.isAdd) ...[
                CustomDropdown(
                  selectedValue: _asking1,
                  label: 'UAE price',
                  options: cubit.SellingPricelist,
                  onChanged: (value) {
                    setState(() {
                      _asking1 = value;
                      sellingPriceAsking = value;
                      if (value != null) {
                        AddPostCubit.get(context)
                            ?.updatesellingPriceAsking(value);
                        EditPostCubit.get(context)
                            ?.updatesellingPriceAsking(value);
                      } else {
                        print("noooooooooooo updateSellingPrice");
                      }
                      if (value != "Typing...") {
                        sellingPriceNumberController?.clear();
                        sortTypingNumber = null;
                        // AddPostCubit.get(context)?.updateSellingPrice("0");
                        // EditPostCubit.get(context)?.updateSellingPrice("0");
                      }
                    });
                  },
                ),

                verticalSpace(4),

                /// Selling Price Text Field
                _asking1 == "Typing..." && widget.isAdd
                    ? AppTextFormField(
                        hintText: 'UAE price Number',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            final formattedValue =
                                _formatNumberWithCommas(newValue.text);
                            return TextEditingValue(
                              text: formattedValue,
                              selection: TextSelection.collapsed(
                                  offset: formattedValue.length),
                            );
                          }),
                        ],
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              !AppRegex.hasNumber(value)) {
                            return 'Please enter a valid Price';
                          }
                          return null;
                        },
                        controller: sellingPriceNumberController,
                        onChange: (v) {
                          try {
                            String numericValue = v.replaceAll(',', '');
                            sortTypingNumber = double.parse(numericValue);
                            sellingPriceValue =
                                numericValue; // <-- تحديث المتغير هنا
                            if (v != null) {
                              AddPostCubit.get(context)
                                  ?.updateSellingPrice(numericValue);
                              EditPostCubit.get(context)
                                  ?.updateSellingPrice(numericValue);
                            } else {
                              print("noooooooooooo updateSellingPrice");
                            }
                          } catch (e) {
                            print('Error parsing selling price: $e');
                            sortTypingNumber = null;
                          }
                        },
                      )
                    : Container(),
                verticalSpace(8),

                if (_showExportFields)
                  Column(
                    children: [
                      CustomDropdown(
                        selectedValue: _exportAsking,
                        label: 'Export Price',
                        options: cubit.exportPricelist,
                        onChanged: (value) {
                          setState(() {
                            _exportAsking = value;
                            _showExportPriceField = value == "Typing...";
                            if (value != null) {
                              AddPostCubit.get(context)
                                  ?.updateexportPriceAsking(value);
                              EditPostCubit.get(context)
                                  ?.updateexportPriceAsking(value);
                            } else {
                              print("noooooooooooo updateSellingPrice");
                            }

                            if (value == "Asking...") {
                              _exportPriceController.clear();
                              priceForExportValue = null;
                              AddPostCubit.get(context)?.updateExportPrice("0");
                              EditPostCubit.get(context)
                                  ?.updateExportPrice("0");
                            }
                          });
                        },
                      ),
                      verticalSpace(4),
                      if (_showExportPriceField)
                        AppTextFormField(
                          hintText: 'Export Price Number',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            TextInputFormatter.withFunction(
                                (oldValue, newValue) {
                              final formattedValue =
                                  _formatNumberWithCommas(newValue.text);
                              return TextEditingValue(
                                text: formattedValue,
                                selection: TextSelection.collapsed(
                                    offset: formattedValue.length),
                              );
                            }),
                          ],
                          validator: (value) {
                            if (_exportAsking == "Typing..." &&
                                (value == null || value.isEmpty)) {
                              return 'Please enter a valid Export Price';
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

                              AddPostCubit.get(context)
                                  ?.updateExportPrice(numericValue);
                              EditPostCubit.get(context)
                                  ?.updateExportPrice(numericValue);
                            } else {
                              priceForExportValue = null;
                              AddPostCubit.get(context)
                                  ?.updateExportPrice(null);
                              EditPostCubit.get(context)
                                  ?.updateExportPrice(null);
                            }
                          },
                        ),
                    ],
                  ),
              ]

              // if(!widget.isAdd)
              // InkWell(
              //   onTap: () {
              //     showMultiSelectBottomSheet(
              //       context: context,
              //       label: 'Selling Country',
              //       options: sortCubit.sellingCountryList,
              //       selectedValues: sortSellingCountry ?? [],
              //       onChanged: (List<String> selected) {
              //         setState(() {
              //           sortSellingCountry = selected;
              //           _showExportFields = selected
              //               .any((item) => item.contains('Export'));
              //           sortSellingUAEOnly = selected.contains('UAE Only')
              //               ? ['Yes']
              //               : ['No'];
              //           sortIsExport = _showExportFields;
              //         });
              //         sortCubit.sortFilterAllField();
              //       },
              //     );
              //   },
              //   child: Container(
              //     padding: EdgeInsets.symmetric(
              //         horizontal: 16.w, vertical: 12.h),
              //     decoration: BoxDecoration(
              //       color: ColorsManager.moreLightGray(context),
              //       borderRadius: BorderRadius.circular(7),
              //       border: Border.all(
              //         color: ColorsManager.lighterGray(context),
              //         width: 1.3,
              //       ),
              //     ),
              //     child: Row(
              //       children: [
              //         Text(
              //           'Selling Country',
              //           style: TextStyles.font14LightGrayRegular(context),
              //         ),
              //         const Spacer(),
              //         Text(
              //           sortSellingCountry == null ||
              //               sortSellingCountry!.isEmpty
              //               ? 'Select Options'
              //               : '${sortSellingCountry!.contains('All') ? sortCubit.sellingCountryList.length - 1 : sortSellingCountry!.length} Selected',
              //           style: TextStyles.font14GrayRegular(context),
              //         ),
              //         const Icon(Icons.arrow_drop_down),
              //       ],
              //     ),
              //   ),
              // ),

              // if (_showExportFields)
              //   Column(
              //     children: [
              //       verticalSpace(8),
              //       Container(
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius: BorderRadius.circular(16.0),
              //           border: Border.all(
              //             color: Colors.grey[300]!,
              //             width: 1.3,
              //           ),
              //         ),
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Padding(
              //               padding: EdgeInsets.only(left: 20.w, top: 12.h),
              //               child: Text(
              //                 'Export To (Select Countries)',
              //                 style: TextStyles.font14LightGrayRegular(context),
              //               ),
              //             ),
              //             MultiCountrySelection(
              //               countries: _getFilteredCountries(),
              //               selectedCountries: _exportCountries,
              //               onChanged: (selectedCountries) {
              //                 setState(() {
              //                   _exportCountries = selectedCountries;
              //                   exportToValue = selectedCountries;
              //                   sortExportTo = selectedCountries;
              //                 });
              //               },
              //             ),
              //             Padding(
              //               padding: const EdgeInsets.symmetric(horizontal: 16),
              //               child: Column(
              //                 children: [
              //                   verticalSpace(8),
              //                   CustomDropdown(
              //                     selectedValue: _exportAsking,
              //                     label: 'Export Price',
              //                     options: cubit.exportPricelist,
              //                     onChanged: (value) {
              //                       setState(() {
              //                         _exportAsking = value;
              //                         _showExportPriceField =
              //                             value == "Typing...";
              //
              //                         if (value != null) {
              //                           AddPostCubit.get(context)?.updateexportPriceAsking(value);
              //                           EditPostCubit.get(context)?.updateexportPriceAsking(value);
              //                         }else{
              //                           print("noooooooooooo updateSellingPrice");
              //                         }
              //
              //                         if (value == "Asking...") {
              //                           _exportPriceController.clear();
              //                           priceForExportValue = null;
              //                         }
              //                       });
              //                     },
              //                   ),
              //                   verticalSpace(8),
              //                   if (_showExportPriceField)
              //                     AppTextFormField(
              //                       hintText: 'Export Price Number',
              //                       keyboardType: TextInputType.number,
              //                       inputFormatters: [
              //                         FilteringTextInputFormatter.digitsOnly,
              //                         TextInputFormatter.withFunction(
              //                                 (oldValue, newValue) {
              //                               final formattedValue =
              //                               _formatNumberWithCommas(
              //                                   newValue.text);
              //                               return TextEditingValue(
              //                                 text: formattedValue,
              //                                 selection: TextSelection.collapsed(
              //                                     offset: formattedValue.length),
              //                               );
              //                             }),
              //                       ],
              //                       validator: (value) {
              //                         if (_exportAsking == "Typing..." &&
              //                             (value == null || value.isEmpty)) {
              //                           return 'Please enter a valid Export Price';
              //                         }
              //                         return null;
              //                       },
              //                       controller: _exportPriceController,
              //                       onChange: (v) {
              //                         String numericValue = v.replaceAll(',', '');
              //                         priceForExportValue = v;
              //                         if (v != null) {
              //                           AddPostCubit.get(context)?.updateExportPrice(numericValue);
              //                           EditPostCubit.get(context)?.updateExportPrice(numericValue);
              //                         }else{
              //                           print("noooooooooooo updateSellingPrice");
              //                         }
              //                       },
              //                     ),
              //                 ],
              //               ),
              //             ),
              //             verticalSpace(8),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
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
