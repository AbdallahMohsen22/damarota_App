import 'dart:developer';
import 'package:damarota_new/core/cache_helper.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/edit_post/cuibt/edit_post_cuibt.dart';
import 'package:damarota_new/features/filtering_sorting/cubit/sorrting_cubit.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../../../core/widgets/drop_down_button_list.dart';
import '../../../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../../posts/variable/add&update.dart';

class TechnicalInformationWidget extends StatefulWidget {
  const TechnicalInformationWidget(
      {required this.isAdd,
      super.key,
      required this.onCarConditionChanged,
      this.isEdite,
      this.isrental = false});
  final bool isAdd;
  final bool? isEdite;
  final bool? isrental;
  final ValueChanged<String> onCarConditionChanged;
  @override
  State<TechnicalInformationWidget> createState() =>
      _TechnicalInformationWidgetState();
}

class _TechnicalInformationWidgetState
    extends State<TechnicalInformationWidget> {
  // String? _zero = 'Zero';
  // String? carConditionValue; // Initialize carConditionValue
  // List<String> carConditionOptions = [];
  String? _zero; // Changed from initializing with 'Zero'
  List<String> carConditionOptions = [];
  bool _isInitialized = false; // Track initialization state
  final List<String> carConditionList = [
    'New',
    'Used',
    'Damage',
  ];

  // @override
  // void initState() {
  //   super.initState();
  //   // Set carConditionValue and options based on profileBusinessActivity1
  //   if (profileBusinessActivity1 != null) {
  //     if (profileBusinessActivity1!.contains('-')) {
  //       // If profileBusinessActivity1 contains multiple options (e.g., "Used-New")
  //       carConditionOptions = profileBusinessActivity1!.split('-');
  //       carConditionValue =
  //           carConditionOptions[0]; // Default to the first option
  //     } else {
  //       // If profileBusinessActivity1 contains only one option (e.g., "Used")
  //       carConditionOptions = [profileBusinessActivity1!];
  //       carConditionValue = profileBusinessActivity1!;
  //       log(carConditionValue.toString());
  //     }
  //   }
  // }

  @override
  void initState() {
    super.initState();

    // Initialize kilo or mills
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final editPostCubit = EditPostCubit.get(context);
      if (editPostCubit != null && widget.isEdite == true) {
        setState(() {
          print(
              "editPostCubit.kmOrMileController: ${editPostCubit.kmOrMileController}");
          kilometresValue = editPostCubit.kilometresValue;
          kmOrMileController = TextEditingController(
            text: editPostCubit.kilometrestypeValue ?? '',
          );
        });
      }
    });

    // Initialize car condition options
    if (profileBusinessActivity1 != null) {
      if (profileBusinessActivity1!.contains('-')) {
        carConditionOptions = profileBusinessActivity1!.split('-');
        carConditionValue = carConditionOptions[0];
      } else {
        carConditionOptions = [profileBusinessActivity1!];
        carConditionValue = profileBusinessActivity1!;
      }

      // Set initial zero value based on condition
      if (carConditionValue == "New") {
        _zero = 'Zero';
        kmOrMileController!.text = '0';
      }
    }
    _isInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    SortingCubits sortCubit = SortingCubits.get(context);
    String? profileBusinessCity =
        CacheHelper.getData(key: "profileBusinessCity");
    print("profileBusinessCityddd...${profileBusinessCity}");
    // Hide Engine Aspirated / Litters / Cylinder when Fuel is Electric (add post + edit post)
    final bool hideCombustionFields =
        ((fuelValue ?? '').toString().toLowerCase() == 'electric');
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
                "Technical Information",
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              ///Fuel
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: fuelValue,
                      label: 'Fuel',
                      options: cubit.fuelList,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select fuel type';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          print("value: $value");
                          fuelValue = value;
                          if ((value ?? '').toString().toLowerCase() ==
                              'electric') {
                            // لو Fuel = Electric (إضافة أو تعديل): امسح قيم حقول البنزين/الديزل
                            engineAspiratedValue = null;
                            littersValue = null;
                            cylinderValue = null;
                          }
                        });
                        EditPostCubit.get(context)?.updatefuelValue(value);
                        AddPostCubit.get(context)?.updatefuelValue(value);

                        // تحديث القيم في الـ Cubit (عشان ما تتبعتش للباك إند)
                        if ((value ?? '').toString().toLowerCase() ==
                            'electric') {
                          EditPostCubit.get(context)
                              ?.updateengineAspiratedValue(null);
                          EditPostCubit.get(context)?.updatelittersValue(null);
                          EditPostCubit.get(context)?.updatecylinderValue(null);

                          AddPostCubit.get(context)
                              ?.updateengineAspiratedValue(null);
                          AddPostCubit.get(context)?.updatelittersValue(null);
                          AddPostCubit.get(context)?.updatecylinderValue(null);
                        }
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Fuel',
                          options: sortCubit.fuelList,
                          selectedValues: sortFuel!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortFuel = selected;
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
                              'Fuel',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortFuel!.isEmpty
                                  ? 'Select Options'
                                  : '${sortFuel!.contains('All') ? sortCubit.fuelList.length - 1 : sortFuel!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Transmission
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: transmissionValue,
                      label: 'Transmission',
                      options: cubit.transmissionList,
                      onChanged: (value) {
                        setState(() {
                          transmissionValue = value;
                        });
                        EditPostCubit.get(context)
                            ?.updatetransmissionValue(value);
                        AddPostCubit.get(context)
                            ?.updatetransmissionValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Transmission',
                          options: sortCubit.transmissionList,
                          selectedValues: sortTransmission!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortTransmission = selected;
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
                              'Transmission',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortTransmission!.isEmpty
                                  ? 'Select Options'
                                  : '${sortTransmission!.contains('All') ? sortCubit.transmissionList.length - 1 : sortTransmission!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Drive System
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: driveSystemValue,
                      label: 'Drive System',
                      options: cubit.driveSystemList,
                      onChanged: (value) {
                        setState(() {
                          driveSystemValue = value;
                        });
                        EditPostCubit.get(context)
                            ?.updatedriveSystemValue(value);
                        AddPostCubit.get(context)
                            ?.updatedriveSystemValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Drive System',
                          options: sortCubit.driveSystemList,
                          selectedValues: sortDriveSystem!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortDriveSystem = selected;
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
                              'Drive System',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortDriveSystem!.isEmpty
                                  ? 'Select Options'
                                  : '${sortDriveSystem!.contains('All') ? sortCubit.driveSystemList.length - 1 : sortDriveSystem!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              if (!hideCombustionFields) ...[
                ///Engine Aspirated
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: engineAspiratedValue,
                        label: 'Engine Aspirated',
                        options: cubit.engineAspiratedList,
                        onChanged: (value) {
                          setState(() {
                            engineAspiratedValue = value;
                          });
                          EditPostCubit.get(context)
                              ?.updateengineAspiratedValue(value);
                          AddPostCubit.get(context)
                              ?.updateengineAspiratedValue(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Engine Aspirated',
                            options: sortCubit.engineAspiratedList,
                            selectedValues: sortEngineAspirated!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortEngineAspirated = selected;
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
                                'Engine Aspirated',
                                style:
                                    TextStyles.font14LightGrayRegular(context),
                              ),
                              const Spacer(),
                              Text(
                                sortEngineAspirated!.isEmpty
                                    ? 'Select Options'
                                    : '${sortEngineAspirated!.contains('All') ? sortCubit.engineAspiratedList.length - 1 : sortEngineAspirated!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                verticalSpace(6),

                ///Litters
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: littersValue,
                        label: 'Litters',
                        //options: cubit.littersList,
                        options: Constants.littersList,
                        onChanged: (value) {
                          setState(() {
                            littersValue = value;
                          });
                          EditPostCubit.get(context)?.updatelittersValue(value);
                          AddPostCubit.get(context)?.updatelittersValue(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Litters',
                            options: sortCubit.filterLitersList,
                            selectedValues: sortLitters!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortLitters = selected;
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
                                'Litters',
                                style:
                                    TextStyles.font14LightGrayRegular(context),
                              ),
                              const Spacer(),
                              Text(
                                sortLitters!.isEmpty
                                    ? 'Select Options'
                                    : '${sortLitters!.contains('All') ? sortCubit.filterLitersList.length - 1 : sortLitters!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                verticalSpace(6),

                ///Cylinder
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: cylinderValue,
                        label: 'Cylinder',
                        options: cubit.cylinderList,
                        onChanged: (value) {
                          setState(() {
                            cylinderValue = value;
                          });
                          EditPostCubit.get(context)
                              ?.updatecylinderValue(value);
                          AddPostCubit.get(context)?.updatecylinderValue(value);
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Cylinder',
                            options: sortCubit.cylinderList,
                            selectedValues: sortCylinder!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortCylinder = selected;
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
                                'Cylinder',
                                style:
                                    TextStyles.font14LightGrayRegular(context),
                              ),
                              const Spacer(),
                              Text(
                                sortCylinder!.isEmpty
                                    ? 'Select Options'
                                    : '${sortCylinder!.contains('All') ? sortCubit.cylinderList.length - 1 : sortCylinder!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                verticalSpace(6),
              ],

              if (!widget.isrental! && (profileBusinessCity != "Rental")) ...[
                ///Car Condition
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: carConditionValue,
                        label: 'Car Condition',
                        options: carConditionOptions,
                        onChanged: (value) {
                          setState(() {
                            carConditionValue = value;
                            if (carConditionValue == "New") {
                              // Force zero mileage for new cars
                              //kilometresValue = cubit.kilometresList[0];
                              kmOrMileController!.text = '0';
                              _zero = 'Zero';
                            } else {
                              // Clear mileage for used/damaged cars
                              kmOrMileController!.text = '';
                              _zero = null;
                            }
                          });
                          widget.onCarConditionChanged(carConditionValue ?? "");
                        },
                      )
                    : const SizedBox(),
                verticalSpace(6),

                /// Always show Millage Km/Mile dropdown

                /// Show mileage input field based on conditions

                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: CustomDropdown(
                        selectedValue: kilometresValue,
                        label: 'Km/Mile',
                        options: cubit.kilometresList,
                        onChanged: (value) {
                          setState(() {
                            kilometresValue = value;
                          });
                          EditPostCubit.get(context)
                              ?.updatekilometresValue(value);
                          AddPostCubit.get(context)
                              ?.updatekilometresValue(value);
                        },
                      ),
                    ),
                    if (carConditionValue != "New" && _zero != "Zero")
                      horizontalSpace(8),
                    if (carConditionValue != "New" && _zero != "Zero")
                      Expanded(
                        flex: 2,
                        child: AppTextFormField(
                          hintText: 'Numbers',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            TextInputFormatter.withFunction(
                                (oldValue, newValue) {
                              // Format the number with commas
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
                            if (value == null || value.isEmpty) {
                              return 'Please enter a valid Number';
                            }
                            return null;
                          },
                          controller: kmOrMileController,
                        ),
                      ),
                  ],
                ),
                if (widget.isAdd && carConditionValue == "New")
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0.w),
                    child: Row(
                      children: [
                        Text(
                          "Number of KM/Mille:",
                          style: TextStyles.font14BlackBold(context),
                        ),
                        horizontalSpace(10),
                        Text(
                          "Zero",
                          style: TextStyles.font14DarkBlueMedium(context),
                        ),
                      ],
                    ),
                  ),
              ]
            ],
          ),
        ),
      ),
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


/*
import 'dart:developer';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/edit_post/cuibt/edit_post_cuibt.dart';
import 'package:damarota_new/features/filtering_sorting/cubit/sorrting_cubit.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../../../core/widgets/drop_down_button_list.dart';
import '../../../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../../posts/variable/add&update.dart';

class TechnicalInformationWidget extends StatefulWidget {
  const TechnicalInformationWidget(
      {required this.isAdd, super.key, required this.onCarConditionChanged, this.isEdite,this.isrental = false});
  final bool isAdd;
  final bool? isEdite;
  final bool? isrental;
  final ValueChanged<String> onCarConditionChanged;
  @override
  State<TechnicalInformationWidget> createState() =>
      _TechnicalInformationWidgetState();
}

class _TechnicalInformationWidgetState
    extends State<TechnicalInformationWidget> {
  // String? _zero = 'Zero';
  // String? carConditionValue; // Initialize carConditionValue
  // List<String> carConditionOptions = [];
  String? _zero; // Changed from initializing with 'Zero'
  List<String> carConditionOptions = [];
  bool _isInitialized = false; // Track initialization state
  final List<String> carConditionList = [
    'New',
    'Used',
    'Damaged',
  ];

  // @override
  // void initState() {
  //   super.initState();
  //   // Set carConditionValue and options based on profileBusinessActivity1
  //   if (profileBusinessActivity1 != null) {
  //     if (profileBusinessActivity1!.contains('-')) {
  //       // If profileBusinessActivity1 contains multiple options (e.g., "Used-New")
  //       carConditionOptions = profileBusinessActivity1!.split('-');
  //       carConditionValue =
  //           carConditionOptions[0]; // Default to the first option
  //     } else {
  //       // If profileBusinessActivity1 contains only one option (e.g., "Used")
  //       carConditionOptions = [profileBusinessActivity1!];
  //       carConditionValue = profileBusinessActivity1!;
  //       log(carConditionValue.toString());
  //     }
  //   }
  // }

  @override
  void initState() {
    super.initState();

    // Initialize kilo or mills

    WidgetsBinding.instance.addPostFrameCallback((_)async {
      final editPostCubit = EditPostCubit.get(context);
      if (editPostCubit != null && widget.isEdite == true) {
        setState(() {
          kilometresValue = editPostCubit.kilometresValue;
          kmOrMileController = TextEditingController(
            text: editPostCubit.kilometrestypeValue?? '',
          );
        });
      }
    });



      // Initialize car condition options
    if (profileBusinessActivity1 != null) {
      if (profileBusinessActivity1!.contains('-')) {
        carConditionOptions = profileBusinessActivity1!.split('-');
        carConditionValue = carConditionOptions[0];
      } else {
        carConditionOptions = [profileBusinessActivity1!];
        carConditionValue = profileBusinessActivity1!;
      }

      // Set initial zero value based on condition
      if (carConditionValue == "New") {
        _zero = 'Zero';
        kmOrMileController!.text = '0';
      }
    }
    _isInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    SortingCubits sortCubit = SortingCubits.get(context);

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
                "Technical Information",
                style: TextStyles.font14BlackBold,
              ),
              verticalSpace(6),

              ///Fuel
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: fuelValue,
                      label: 'Fuel',
                      options: cubit.fuelList,

                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select fuel type';
                  }
                  return null;
                },
                      onChanged: (value) {
                        setState(() {
                          fuelValue = value;
                        });
                        EditPostCubit.get(context)?.updatefuelValue(value);
                        AddPostCubit.get(context)?.updatefuelValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Fuel',
                          options: sortCubit.fuelList,
                          selectedValues: sortFuel!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortFuel = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Fuel',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortFuel!.isEmpty
                                  ? 'Select Options'
                                  : '${sortFuel!.contains('All') ? sortCubit.fuelList.length - 1 : sortFuel!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),



              verticalSpace(6),

              ///Transmission
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: transmissionValue,
                      label: 'Transmission',
                      options: cubit.transmissionList,
                      onChanged: (value) {
                        setState(() {
                          transmissionValue = value;
                        });
                        EditPostCubit.get(context)?.updatetransmissionValue(value);
                        AddPostCubit.get(context)?.updatetransmissionValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Transmission',
                          options: sortCubit.transmissionList,
                          selectedValues: sortTransmission!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortTransmission = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Transmission',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortTransmission!.isEmpty
                                  ? 'Select Options'
                                  : '${sortTransmission!.contains('All') ? sortCubit.transmissionList.length - 1 : sortTransmission!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Drive System
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: driveSystemValue,
                      label: 'Drive System',
                      options: cubit.driveSystemList,
                      onChanged: (value) {
                        setState(() {
                          driveSystemValue = value;
                        });
                        EditPostCubit.get(context)?.updatedriveSystemValue(value);
                        AddPostCubit.get(context)?.updatedriveSystemValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Drive System',
                          options: sortCubit.driveSystemList,
                          selectedValues: sortDriveSystem!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortDriveSystem = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Drive System',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortDriveSystem!.isEmpty
                                  ? 'Select Options'
                                  : '${sortDriveSystem!.contains('All') ? sortCubit.driveSystemList.length - 1 : sortDriveSystem!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Litters
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: littersValue,
                      label: 'Litters',
                      //options: cubit.littersList,
                options: Constants.littersList,
                onChanged: (value) {
                  setState(() {
                    littersValue = value;
                  });
                  EditPostCubit.get(context)?.updatelittersValue(value);
                  AddPostCubit.get(context)?.updatelittersValue(value);
                },
              ) : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Litters',
                          options: sortCubit.filterLitersList,
                          selectedValues: sortLitters!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortLitters = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Litters',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortLitters!.isEmpty
                                  ? 'Select Options'
                                  : '${sortLitters!.contains('All') ? sortCubit.filterLitersList.length - 1 : sortLitters!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Cylinder
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: cylinderValue,
                      label: 'Cylinder',
                      options: cubit.cylinderList,
                      onChanged: (value) {
                        setState(() {
                          cylinderValue = value;
                        });
                        EditPostCubit.get(context)?.updatecylinderValue(value);
                        AddPostCubit.get(context)?.updatecylinderValue(value);
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Cylinder',
                          options: sortCubit.cylinderList,
                          selectedValues: sortCylinder!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortCylinder = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Cylinder',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortCylinder!.isEmpty
                                  ? 'Select Options'
                                  : '${sortCylinder!.contains('All') ? sortCubit.cylinderList.length - 1 : sortCylinder!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Engine Aspirated
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: engineAspiratedValue,
                      label: 'Engine Aspirated',
                      options: cubit.engineAspiratedList,
                      onChanged: (value) {
                        setState(() {
                          engineAspiratedValue = value;
                        });
                        EditPostCubit.get(context)?.updateengineAspiratedValue(value);
                        AddPostCubit.get(context)?.updateengineAspiratedValue(value);

                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Engine Aspirated',
                          options: sortCubit.engineAspiratedList,
                          selectedValues: sortEngineAspirated!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortEngineAspirated = selected;
                            });
                            sortCubit.sortFilterAllField();
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: ColorsManager.lighterGray,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Engine Aspirated',
                              style: TextStyles.font14LightGrayRegular,
                            ),
                            const Spacer(),
                            Text(
                              sortEngineAspirated!.isEmpty
                                  ? 'Select Options'
                                  : '${sortEngineAspirated!.contains('All') ? sortCubit.engineAspiratedList.length - 1 : sortEngineAspirated!.length} Selected',
                              style: TextStyles.font14GrayRegular,
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Car Condition
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: carConditionValue,
                      label: 'Car Condition',
                      options: carConditionOptions,
                      onChanged: (value) {
                        setState(() {
                          carConditionValue = value;
                          if (carConditionValue == "New") {
                            // Force zero mileage for new cars
                            //kilometresValue = cubit.kilometresList[0];
                            kmOrMileController!.text = '0';
                            _zero = 'Zero';
                          } else {
                            // Clear mileage for used/damaged cars
                            kmOrMileController!.text = '';
                            _zero = null;
                          }
                        });
                        widget.onCarConditionChanged(carConditionValue ?? "");
                      },
                    )
                  : // In the MultipleDrobDown for 'Car Condition' in TechnicalInformationWidget
                  // MultipleDrobDown(
                  //     label: 'Car Condition',
                  //     onChanged: (List<String> x) {
                  //       setState(() {
                  //         sortConditionMotorList = x;
                  //         if (x.isNotEmpty) {
                  //           sortConditionMotor = x[0].toLowerCase();
                  //         }
                  //       });
                  //       sortCubit.sortFilterAllField();
                  //     },
                  //     options: carConditionList,
                  //     selectedValues: sortConditionMotorList ?? [],
                  //   ),
                  const SizedBox(),
              verticalSpace(6),

              /// Always show Millage Km/Mile dropdown
              Row(
                children: [
                  Expanded(
                      child: widget.isAdd
                          ? CustomDropdown(
                              selectedValue: kilometresValue?? null,
                              label: 'Millage Km Or Mile',
                              options: cubit.kilometresList,
                              onChanged: (value) {
                                setState(() {
                                  kilometresValue = value;
                                });
                                EditPostCubit.get(context)?.updatekilometresValue(value);
                                AddPostCubit.get(context)?.updatekilometresValue(value);
                              },
                            )
                          : InkWell(
                              onTap: () {
                                showMultiSelectBottomSheet(
                                  context: context,
                                  label: 'Millage Km Or Mile',
                                  options: sortCubit.kilometresList,
                                  selectedValues: sortMillageKm!,
                                  onChanged: (List<String> selected) {
                                    setState(() {
                                      sortMillageKm = selected;
                                    });
                                    sortCubit.sortFilterAllField();
                                  },
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  color: ColorsManager.moreLightGray,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: ColorsManager.lighterGray,
                                    width: 1.3,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'Millage Km Or Mile',
                                      style: TextStyles.font14LightGrayRegular,
                                    ),
                                    const Spacer(),
                                    Text(
                                      sortMillageKm!.isEmpty
                                          ? 'Select Options'
                                          : '${sortMillageKm!.contains('All') ? sortCubit.kilometresList.length - 1 : sortMillageKm!.length} Selected',
                                      style: TextStyles.font14GrayRegular,
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              ))),
                  horizontalSpace(5),
                  // Show Number of KM/Mille dropdown only for add screen
                  if (widget.isAdd) ...[
                    Expanded(
                      child: CustomDropdown(
                        selectedValue:
                            _isInitialized ? _zero : null, // Null initially
                        label: 'Number of KM/Mille',
                        options: carConditionValue == "New"
                            ? ['Zero']
                            : cubit.zeroTypingList
                                .where((option) => option != "Zero")
                                .toList(),
                        onChanged: (value) {
                          setState(() {
                            _zero = value;
                            if (_zero == "Zero") {
                              kmOrMileController!.text = '0';
                            } else {
                              kmOrMileController!.text = '';
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ],
              ),
              verticalSpace(6),

              /// Show mileage input field based on conditions
              if (widget.isAdd && carConditionValue != "New" && _zero != "Zero")
                AppTextFormField(
                  hintText: 'Numbers of km/mile',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      // Format the number with commas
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
                    if (value == null || value.isEmpty) {
                      return 'Please enter a valid Number';
                    }
                    return null;
                  },
                  controller: kmOrMileController,
                )
              else if (widget.isAdd && carConditionValue == "New")
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.0.w),
                  child: Row(
                    children: [
                      Text(
                        "Number of KM/Mille:",
                        style: TextStyles.font14BlackBold,
                      ),
                      horizontalSpace(10),
                      Text(
                        "Zero",
                        style: TextStyles.font14DarkBlueMedium,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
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


 */