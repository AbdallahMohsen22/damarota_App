import 'dart:developer';

import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/app_regs.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../../../core/widgets/drop_down_button_list.dart';
import '../../../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../../posts/variable/add&update.dart';

class SellingPriceInformation extends StatefulWidget {
  const SellingPriceInformation({super.key});

  @override
  State<SellingPriceInformation> createState() =>
      _SellingPriceInformationState();
}

class _SellingPriceInformationState extends State<SellingPriceInformation> {
  final String _asking1 = 'Asking';
  String _asking2 = 'Asking';
  String? primary;
  String? secondary;
  String? loss;
  String? key;
  String? sale;
  String? start;
  bool _showMonthlyPrice = false;
  bool _showExportFields = false;
  @override
  void initState() {
    super.initState();
    _showMonthlyPrice =
        paymentMethodValue?.toLowerCase().contains("bank") ?? false;
    _showExportFields = sellingCountryValue?.contains("Export") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    logger.d(profileBusinessActivity1 != 'Damage Cars');
    logger.d(profileBusinessActivity1 != 'Used & Damage Cars');
    logger.d(profileBusinessActivity1 != 'New & Damage Cars');
    logger.d(profileBusinessActivity1 != 'Used & New & Damage');
    AddPostCubit cubit = AddPostCubit.get(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Selling Price Information",
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              !carConditionValue!.contains('Damage')
                  // profileBusinessActivity1 != 'Used & Damage Cars' &&
                  // profileBusinessActivity1 != 'New & Damage Cars' &&
                  // profileBusinessActivity1 != 'New & Damage Cars' &&
                  // profileBusinessActivity1 != 'Used & New & Damage'
                  ? Column(
                      children: [
                        ///Warranty
                        DropdownButtonFormField<String>(
                          value: warrantyValue,
                          onChanged: (String? newValue) {
                            // Update the selected value
                            warrantyValue = newValue ?? '';
                          },
                          items: cubit.warrantyList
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
                              borderSide:  BorderSide(
                                color: ColorsManager.mainBlue(context),
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide:  BorderSide(
                                color: ColorsManager.lighterGray(context),
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide:  BorderSide(
                                color: Colors.red,
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            labelStyle: TextStyles.font14LightGrayRegular(context),
                            labelText: 'Warranty',
                            fillColor: ColorsManager.moreLightGray(context),
                            filled: true,
                          ),
                        ),
                        verticalSpace(6),

                        ///Selling Country
                        DropdownButtonFormField<String>(
                          value: sellingCountryValue,
                          onChanged: (String? newValue) {
                            setState(() {
                              sellingCountryValue = newValue ?? '';
                              _showExportFields =
                                  newValue?.contains("Export") ?? false;
                            });
                          },
                          items: cubit.sellingCountryList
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
                              borderSide:  BorderSide(
                                color: ColorsManager.mainBlue(context),
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide:  BorderSide(
                                color: ColorsManager.lighterGray(context),
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 1.3,
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            labelStyle: TextStyles.font14LightGrayRegular(context),
                            labelText: 'Selling Country',
                            fillColor: ColorsManager.moreLightGray(context),
                            filled: true,
                          ),
                        ),
                        if (_showExportFields) ...[
                          MultipleDrobDown(
                            label: 'Export To',
                            showSelectAll: true,
                            placeholder: 'Select country',
                            onChanged: (List<String> values) {
                              setState(() {
                                exportToValue = values;
                              });
                              log(exportToValue.toString());
                            },
                            options: const [
                              'Country 1',
                              'Country 2',
                              'Country 3',
                              'Country 4',
                              'Country 5',
                            ],
                            selectedValues: exportToValue ?? [],
                          ),
                          verticalSpace(6),
                          AppTextFormField(
                            hintText: 'Export Price',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid Export Price';
                              }
                            },
                            onChange: (value) {
                              setState(() {
                                priceForExportValue = value;
                              });
                            },
                          ),
                          verticalSpace(6),
                        ],
                        // verticalSpace(6),
                        profileBusinessGate == 'Auction' &&
                                carConditionValue == 'Used'
                            ? Column(
                                children: [
                                  CustomDropdown(
                                    label: 'Keys',
                                    onChanged: (value) {
                                      key = value;
                                    },
                                    options: const ['Yes', 'No'],
                                    selectedValue: key,
                                  ),
                                  verticalSpace(6),
                                  CustomDropdown(
                                    label: 'Sale',
                                    onChanged: (value) {
                                      sale = value;
                                    },
                                    options: const ['Yes', 'No'],
                                    selectedValue: sale,
                                  ),
                                  verticalSpace(6),
                                  CustomDropdown(
                                    label: 'Start',
                                    onChanged: (value) {
                                      start = value;
                                    },
                                    options: const ['Yes', 'No'],
                                    selectedValue: start,
                                  ),
                                ],
                              )
                            : Container(),

                        ///Payment Method
                        profileBusinessGate != "Auction"
                            ? DropdownButtonFormField<String>(
                                value: paymentMethodValue,
                                onChanged: (String? newValue) {
                                  if (mounted) {
                                    setState(() {
                                      paymentMethodValue = newValue ?? '';
                                      _showMonthlyPrice = newValue
                                              ?.toLowerCase()
                                              .contains("bank") ??
                                          false;
                                      log("Payment Method changed to: $newValue, Show Monthly: $_showMonthlyPrice");
                                    });
                                  }
                                },
                                items: cubit.PaymentMethodList.map<
                                    DropdownMenuItem<String>>((String value) {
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
                                    borderSide:  BorderSide(
                                      color: ColorsManager.mainBlue(context),
                                      width: 1.3,
                                    ),
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide:  BorderSide(
                                      color: ColorsManager.lighterGray(context),
                                      width: 1.3,
                                    ),
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.3,
                                    ),
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.3,
                                    ),
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  labelStyle: TextStyles.font14LightGrayRegular(context),
                                  labelText: 'Payment Method',
                                  fillColor: ColorsManager.moreLightGray(context),
                                  filled: true,
                                ),
                              )
                            : Container(),
                      ],
                    )
                  : Column(
                      children: [
                        CustomDropdown(
                          label: 'Primary Damage',
                          onChanged: (value) {
                            primary = value;
                          },
                          options: const [
                            'Nill',
                            'All',
                            'Front',
                            'Front Right',
                            'Front Left',
                            'Rear',
                            'Rear Right',
                            'Rear Left',
                            'Right side',
                            'Left Side',
                            'Roof',
                          ],
                          selectedValue: primary,
                        ),
                        verticalSpace(6),
                        CustomDropdown(
                          label: 'Secondary Damage',
                          onChanged: (value) {
                            secondary = value;
                          },
                          options: const [
                            'Nill',
                            'All',
                            'Chassis',
                            'Gearbox',
                            'Engine',
                            'Suspension',
                            'Mechanical',
                            'Electrical',
                            'Interior',
                            'Body',
                            'Doors',
                            'Steering',
                            'Dashboard',
                          ],
                          selectedValue: secondary,
                        ),
                        verticalSpace(6),
                        CustomDropdown(
                          label: 'Loss Type',
                          onChanged: (value) {
                            loss = value;
                          },
                          options: const [
                            'Nill',
                            'Drowned',
                            'Burned',
                            'Stored',
                            'Accident',
                            'Violations',
                          ],
                          selectedValue: loss,
                        ),
                        verticalSpace(6),
                        CustomDropdown(
                          label: 'Keys',
                          onChanged: (value) {
                            key = value;
                          },
                          options: const ['Yes', 'No'],
                          selectedValue: key,
                        ),
                        verticalSpace(6),
                        CustomDropdown(
                          label: 'Sale',
                          onChanged: (value) {
                            sale = value;
                          },
                          options: const ['Yes', 'No'],
                          selectedValue: sale,
                        ),
                        verticalSpace(6),
                        CustomDropdown(
                          label: 'Start',
                          onChanged: (value) {
                            start = value;
                          },
                          options: const ['Yes', 'No'],
                          selectedValue: start,
                        ),
                      ],
                    ),
              verticalSpace(6),

              ///Selling Price
              // DropdownButtonFormField<String>(
              //   value: sellingPriceValue ?? "0",
              //   onChanged: (String? newValue) {
              //     // Update the selected value
              //     sellingPriceValue = newValue ?? '';
              //     setState(() {
              //       _asking1 = newValue;
              //     });
              //   },
              //   items: cubit.SellingPricelist.map<DropdownMenuItem<String>>(
              //       (String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   style: TextStyles.font14DarkBlueMedium,
              //   decoration: InputDecoration(
              //     isDense: true,
              //     contentPadding:
              //         EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              //     focusedBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.mainBlue,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     enabledBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.lighterGray,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     errorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     focusedErrorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     labelStyle: TextStyles.font14LightGrayRegular,
              //     labelText: profileBusinessGate != 'Auction'
              //         ? 'Selling Price'
              //         : 'Current Bid',
              //     fillColor: ColorsManager.moreLightGray,
              //     filled: true,
              //   ),
              // ),
              verticalSpace(6),

              verticalSpace(6),

              ///Monthly Price (Conditional)
              if (_showMonthlyPrice) ...[
                DropdownButtonFormField<String>(
                  value: monthlyPriceValue ?? "0",
                  onChanged: (String? newValue) {
                    // Update the selected value
                    monthlyPriceValue = newValue ?? '';
                    setState(() {
                      _asking2 = newValue ?? "";
                    });
                  },
                  items: cubit.MonthlyPricelist.map<DropdownMenuItem<String>>(
                      (String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  style: TextStyles.font14DarkBlueMedium(context),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    focusedBorder: OutlineInputBorder(
                      borderSide:  BorderSide(
                        color: ColorsManager.mainBlue(context),
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide:  BorderSide(
                        color: ColorsManager.lighterGray(context),
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.3,
                      ),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    labelStyle: TextStyles.font14LightGrayRegular(context),
                    labelText: 'Monthly Price',
                    fillColor: ColorsManager.moreLightGray(context),
                    filled: true,
                  ),
                ),
                verticalSpace(6),
                _asking2 != "Asking"
                    ? AppTextFormField(
                        hintText: 'Monthly Price Number',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              !AppRegex.hasNumber(value)) {
                            return 'Please enter a valid Price';
                          }
                        },
                        controller: monthlyPriceNumberController,
                      )
                    : Container(),
                verticalSpace(6),
              ],

              // /Location
              DropdownButtonFormField<String>(
                value: locationValueController!.text.isNotEmpty
                    ? cubit.locationValue
                    : null,
                onChanged: (String? newValue) {
                  // Update the selected value
                  locationValueController!.text = newValue ?? '';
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
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  focusedBorder: OutlineInputBorder(
                    borderSide:  BorderSide(
                      color: ColorsManager.mainBlue(context),
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide:  BorderSide(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  labelStyle: TextStyles.font14LightGrayRegular(context),
                  labelText: 'Location motor',
                  fillColor: ColorsManager.moreLightGray(context),
                  filled: true,
                ),
              ),
              verticalSpace(6),
              //
              // ///category1
              // DropdownButtonFormField<String>(
              //   value: cubit.cat1Controller.text.isNotEmpty ? cubit.cat1 : null,
              //   onChanged: (String? newValue) {
              //     // Update the selected value
              //     cubit.cat1Controller.text = newValue ?? '';
              //   },
              //   items: cubit.cat1_list
              //       .map<DropdownMenuItem<String>>((String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   style: TextStyles.font14DarkBlueMedium,
              //   decoration: InputDecoration(
              //     isDense: true,
              //     contentPadding:
              //         EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              //     focusedBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.mainBlue,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     enabledBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.lighterGray,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     errorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     focusedErrorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     labelStyle:  TextStyles.font14LightGrayRegular,
              //     labelText: 'Category1',
              //     fillColor: ColorsManager.moreLightGray,
              //     filled: true,
              //   ),
              // ),
              // verticalSpace(6),
              //
              // ///category2
              // DropdownButtonFormField<String>(
              //   value: cubit.cat2Controller.text.isNotEmpty ? cubit.cat2 : null,
              //   onChanged: (String? newValue) {
              //     // Update the selected value
              //     cubit.cat2Controller.text = newValue ?? '';
              //   },
              //   items: cubit.cat2_list
              //       .map<DropdownMenuItem<String>>((String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   style: TextStyles.font14DarkBlueMedium,
              //   decoration: InputDecoration(
              //     isDense: true,
              //     contentPadding:
              //         EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              //     focusedBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.mainBlue,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     enabledBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: ColorsManager.lighterGray,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     errorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     focusedErrorBorder: OutlineInputBorder(
              //       borderSide: const BorderSide(
              //         color: Colors.red,
              //         width: 1.3,
              //       ),
              //       borderRadius: BorderRadius.circular(16.0),
              //     ),
              //     labelStyle:  TextStyles.font14LightGrayRegular,
              //     labelText: 'Category2',
              //     fillColor: ColorsManager.moreLightGray,
              //     filled: true,
              //   ),
              // ),
              // verticalSpace(6),
            ],
          ),
        ),
      ),
    );
  }
}
