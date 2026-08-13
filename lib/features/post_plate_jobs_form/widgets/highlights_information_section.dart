import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/post_form_option_labels.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../../core/widgets/mulituple_drob_down.dart';
import '../../../generated/l10n.dart';
import '../../filtering_sorting/sort_filter_variable.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';

class HighlightsInformationSection extends StatefulWidget {
  final Map<String, dynamic> config;
  final String postType;
  final bool isEdit;

  const HighlightsInformationSection({
    super.key,
    required this.config,
    required this.postType,
    this.isEdit = false,
  });

  @override
  State<HighlightsInformationSection> createState() =>
      _HighlightsInformationSectionState();
}

class _HighlightsInformationSectionState
    extends State<HighlightsInformationSection> {
  bool _showExportFields = false;
  List<String> _exportCountries = [];

  /// In edit mode, hide fields that have no value
  bool _hideIfEmpty(dynamic value) {
    if (!widget.isEdit) return false;
    if (value == null) return true;
    if (value is String && value.isEmpty) return true;
    if (value is List && value.isEmpty) return true;
    return false;
  }

  String _addSpace(String value) {
    switch (value) {
      case 'SellingInUAEonly':
        return 'Selling In UAE only';
      case 'SellingToExportonly':
        return 'Selling To Export only';
      case 'UAE&ExportSelling':
        return 'UAE & Export Selling';
      case 'UAEAgentWarranty':
        return 'UAE Agent Warranty';
      case 'CertifiedWarranty':
        return 'Certified Warranty';
      case 'SellerWarrantyUntilRegistration':
        return 'Seller Warranty Until Registration';
      case 'SellerWarrantyUntilDelivery':
        return 'Seller Warranty Until Delivery';
      default:
        return value;
    }
  }

  void _updateExportFieldsVisibility(String? sc) {
    setState(() {
      _showExportFields =
          sc != null && (sc.contains('Export') || sc.contains('export'));
      sortIsExport = _showExportFields;
    });
    try {
      final cubit = context.read<BasePostFormCubit>();
      cubit.isExport = _showExportFields;
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final cubit = context.read<BasePostFormCubit>();
        _updateExportFieldsVisibility(cubit.sellingCountryValue);
        if (cubit.exportToValue != null) {
          setState(() {
            _exportCountries = List<String>.from(cubit.exportToValue!);
          });
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.postType == 'rent') {
      return const SizedBox.shrink();
    }

    final cubit = context.watch<BasePostFormCubit>();
    final showLocation = widget.config['location'] == true;
    final showSellingCountry = widget.config['sellingCountry'] == true;
    final showWarrantyConfig = widget.config['warranty'] == true;
    final showDamagesConfig = widget.config['damages'] == true;
    final showPrimarySecondaryConfig =
        widget.config['showPrimarySecondaryDamage'] != false;

    // Derived Warranty check: Web says (typeConfig.warranty && postType !== sellDamage && carCondition !== Damage) || ((auctionUsed or Damage) && condition is used)
    bool showWarranty = false;
    if (showWarrantyConfig &&
        widget.postType != 'sellDamage' &&
        cubit.carConditionValue != 'Damage') {
      showWarranty = true;
    } else if ((widget.postType == 'auctionUsed' ||
            widget.postType == 'auctionDamage') &&
        cubit.carConditionValue == 'Used') {
      showWarranty = true;
    }

    bool showDamagesSection =
        showDamagesConfig || cubit.carConditionValue == 'Damage';

    // Primary/secondary damages check
    bool showPrimarySecondaryDamages = false;
    if (widget.postType == 'auctionUsed' ||
        widget.postType == 'auctionDamage') {
      showPrimarySecondaryDamages = (cubit.carConditionValue == 'Damage');
    } else {
      showPrimarySecondaryDamages =
          (showPrimarySecondaryConfig || cubit.carConditionValue == 'Damage');
    }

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
                S.of(context).highlightsInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(12),
              // if (showLocation && !_hideIfEmpty(cubit.locationValue)) ...[
              //   DropdownButtonFormField<String>(
              //     initialValue: cubit.locationValue,
              //     onChanged: (String? newValue) {
              //       cubit.locationValueController?.text = newValue ?? '';
              //       cubit.updateLocationValue(newValue);
              //     },
              //     items: PostFormConstants.locationList
              //         .map<DropdownMenuItem<String>>((String value) {
              //       return DropdownMenuItem<String>(
              //         value: value,
              //         child: Text(value),
              //       );
              //     }).toList(),
              //     style: TextStyles.font14DarkBlueMedium(context),
              //     decoration: InputDecoration(
              //       isDense: true,
              //       contentPadding:
              //           EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              //       focusedBorder: OutlineInputBorder(
              //         borderSide: BorderSide(
              //             color: ColorsManager.deepGold(context), width: 1.3),
              //         borderRadius: BorderRadius.circular(7.0),
              //       ),
              //       enabledBorder: OutlineInputBorder(
              //         borderSide: BorderSide(
              //             color: ColorsManager.lighterGray(context),
              //             width: 1.3),
              //         borderRadius: BorderRadius.circular(7.0),
              //       ),
              //       labelStyle: TextStyles.font14LightGrayRegular(context),
              //       labelText: S.of(context).locationMotor,
              //       fillColor: ColorsManager.moreLightGray(context),
              //       filled: true,
              //     ),
              //   ),
              //   verticalSpace(8),
              // ],
              if (showSellingCountry &&
                  !_hideIfEmpty(cubit.sellingCountryValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.sellingCountryValue,
                  label: S.of(context).sellingCountry,
                  options: PostFormConstants.sellingCountryList,
                  optionLabelBuilder: PostFormOptionLabels.translate,
                  onChanged: (value) {
                    setState(() {
                      _updateExportFieldsVisibility(value);
                    });
                    cubit.updateSellingCountry(value);
                    if (!(cubit.isExport ?? false) ||
                        value == 'Selling In UAE only') {
                      cubit.updateExportPrice('0');
                      cubit.updateExportTo([]);
                    }
                  },
                ),
                // verticalSpace(6),
                // if (_showExportFields && !_hideIfEmpty(_exportCountries)) ...[
                //   MultipleDrobDown(
                //     selectedValues: _exportCountries,
                //     label: 'Export to (which country)',
                //     options: PostFormConstants.exportCountryList,
                //     showSelectAll: true,
                //     placeholder: 'Select country',
                //     onChanged: (values) {
                //       setState(() {
                //         _exportCountries = values;
                //       });
                //       cubit.updateExportTo(values);
                //     },
                //   ),
                //   verticalSpace(6),
                // ],
              ],
              // if (showWarranty && !_hideIfEmpty(cubit.warrantyValue)) ...[
              //   CustomDropdown(
              //     selectedValue: cubit.warrantyValue,
              //     label: S.of(context).warranty,
              //     options: PostFormConstants.warrantyList,
              //     onChanged: (value) {
              //       cubit.updateWarranty(_addSpace(value ?? ''));
              //     },
              //   ),
              //   verticalSpace(6),
              // ],
              if (showDamagesSection) ...[
                // if (showPrimarySecondaryDamages) ...[
                //   if (!_hideIfEmpty(cubit.primaryValues)) ...[
                //     // MultipleDrobDown(
                //     //   selectedValues: cubit.primaryValues,
                //     //   label: 'Primary Damage',
                //     //   options: PostFormConstants.primaryDamageList,
                //     //   showSelectAll: true,
                //     //   onChanged: (values) => cubit.updatePrimaryValues(values),
                //     // ),
                //     // CustomDropdown(
                //     //   selectedValue: cubit.primaryValues.isNotEmpty
                //     //       ? cubit.primaryValues.first
                //     //       : null,
                //     //   label: 'Primary Damage',
                //     //   options: PostFormConstants.primaryDamageList
                //     //       .where((e) => e != 'All')
                //     //       .toList(),
                //     //   onChanged: (value) => cubit.updatePrimaryValues(
                //     //     value != null ? [value] : [],
                //     //   ),
                //     // ),
                //     CustomDropdown(
                //       selectedValue: cubit.primaryValues.isNotEmpty
                //           ? cubit.primaryValues.first
                //           : null,
                //       label: S.of(context).primaryDamages,
                //       options: PostFormConstants.primaryDamageList
                //           .where((e) => e != 'All')
                //           .toList(),
                //       optionLabelBuilder: PostFormOptionLabels.translate,
                //       onChanged: (value) => cubit.updatePrimaryValues(
                //         value != null ? [value] : [],
                //       ),
                //     ),

                //     verticalSpace(6),
                //   ],
                //   if (!_hideIfEmpty(cubit.secondaryValues)) ...[
                //     // MultipleDrobDown(
                //     //   selectedValues: cubit.secondaryValues,
                //     //   label: 'Secondary Damage',
                //     //   options: PostFormConstants.secondaryDamageList,
                //     //   showSelectAll: true,
                //     //   onChanged: (values) =>
                //     //       cubit.updateSecondaryValues(values),
                //     // ),
                //     CustomDropdown(
                //       selectedValue: cubit.secondaryValues.isNotEmpty
                //           ? cubit.secondaryValues.first
                //           : null,
                //       label: 'Secondary Damage',
                //       options: PostFormConstants.secondaryDamageList
                //           .where((e) => e != 'All')
                //           .toList(),
                //       onChanged: (value) => cubit.updateSecondaryValues(
                //         value != null ? [value] : [],
                //       ),
                //     ),

                //     verticalSpace(6),
                //   ],
                // ],
                if (!_hideIfEmpty(cubit.loseTypeValue)) ...[
                  CustomDropdown(
                    selectedValue: cubit.loseTypeValue,
                    label: S.of(context).lossType,
                    options: PostFormConstants.lossTypeList,
                    optionLabelBuilder: PostFormOptionLabels.translate,
                    onChanged: (value) => cubit.updateLoseTypeValue(value),
                  ),
                  verticalSpace(6),
                  // ],
                  // if (!_hideIfEmpty(cubit.startValue)) ...[
                  //   CustomDropdown(
                  //     selectedValue: cubit.startValue,
                  //     label: S.of(context).start,
                  //     options: PostFormConstants.yesNoList,
                  //     onChanged: (value) => cubit.updateStartValue(value),
                  //   ),
                  //   verticalSpace(6),
                  // ],
                  // if (!_hideIfEmpty(cubit.saleValue)) ...[
                  //   CustomDropdown(
                  //     selectedValue: cubit.saleValue,
                  //     label: 'Sale DUC',
                  //     options: PostFormConstants.yesNoList,
                  //     onChanged: (value) => cubit.updateSaleValue(value),
                  //   ),
                  //   verticalSpace(6),
                  // ],
                  // if (!_hideIfEmpty(cubit.keysValue)) ...[
                  //   CustomDropdown(
                  //     selectedValue: cubit.keysValue,
                  //     label: S.of(context).keys,
                  //     options: PostFormConstants.yesNoList,
                  //     onChanged: (value) => cubit.updateKeysValue(value),
                  //   ),
                  verticalSpace(6),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
