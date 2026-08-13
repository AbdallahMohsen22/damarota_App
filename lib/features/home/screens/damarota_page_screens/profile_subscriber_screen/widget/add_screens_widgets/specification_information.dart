import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/widgets/drop_down_button_list.dart';
import 'package:damarota_new/features/filtering_sorting/cubit/sorrting_cubit.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/cache_helper.dart';
import '../../../../../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../../edit_post/cuibt/edit_post_cuibt.dart';
import '../../../../../../posts/variable/add&update.dart';
import '../../add_screen/cubit/add_post_cubit.dart';

/// Define a mapping of Motor World to Body Type lists
final Map<String, List<String>> motorWorldToBodyType = {
  'High performance Motors': ['Super Sport', 'Grand Tourer'],
  'Old Motors': [
    'Classic Cars',
    // 'Micro',
    // 'Hatch',
    // 'Cuv',
    // 'Mpv',
    // 'Suv',
    // 'Pick',
    // 'Coupe',
    // 'Convertible',
    // 'Sedan',
    // 'Station',
    // 'Limousine'
  ],
  'Light and Medium Motors': [
    'Micro',
    'Hatch',
    'Cuv',
    'Mpv',
    'Suv',
    'Pick',
    'Coupe',
    'Convertible',
    'Sedan',
    'Station',
    'Limousine',
  ],
  'Commercial Motors': [
    'Minivan',
    'Van',
    'Caravan',
    'Minibus',
    'Bus',
    'Ambulance',
  ],
  'Special Motors': [
    "Special Purpose",
    'Micro',
    'Hatch',
    'Cuv',
    'Mpv',
    'Suv',
    'Pick',
    'Coupe',
    'Convertible',
    'Sedan',
    'Station',
    'Limousine',
    'Super Sport',
    'Grand Tourer',
    'Minivan',
    'Van',
    'Caravan',
    'Minibus',
    'Bus',
  ],
  'Modified & Custom Motors': [
    "Modified Cars",
    'Micro',
    'Hatch',
    'CUV',
    'MPV',
    'SUV',
    'Pick',
    'Coupe',
    'Convertible',
    'Sedan',
    'Station',
    'Limousine',
    'Minivan',
    'Van',
    'Caravan',
    'Minibus',
    'Bus',
  ],
  // 'Terrain Motors': ['ATV', 'UTV', '3 Wheels'],
  // 'Service Motors': ['Jet Water', 'Sigh Seeing', 'Golf Cart'],
  // 'Heavy Motors': ['Truck', 'Trailer', 'Equipment'],
};

class SpecificationInformation extends StatefulWidget {
  final String? bodyType;
  final String? motorWorld;
  final bool isAdd;
  final bool? isrental;
  const SpecificationInformation({
    super.key,
    this.bodyType,
    this.motorWorld,
    required this.isAdd,
    this.isrental = false,
  });

  @override
  State<SpecificationInformation> createState() =>
      _SpecificationInformationState();
}

class _SpecificationInformationState extends State<SpecificationInformation> {
  // String? selectedMotorWorld;
  List<String>? bodyTypeOptions;
  // String? selectedBodyType;

  @override
  void initState() {
    super.initState();

    // // ✅ أولاً: تعيين postMotorWorld من widget
    // postMotorWorld = widget.motorWorld ?? 'Light and Medium Motors';
    //
    // // ✅ ثانيًا: تحديث قائمة Body Types بناءً على القيمة الجديدة لـ motorWorld
    // bodyTypeOptions = motorWorldToBodyType[postMotorWorld];
    //
    // // ✅ ثالثًا: تعيين bodyType من widget
    // bodyType = widget.bodyType ?? 'Classic Cars';
    //
    // // ✅ رابعًا: التحقق من وجود القيمة في القائمة
    // if (bodyTypeOptions != null && !bodyTypeOptions!.contains(bodyType)) {
    //   bodyType = bodyTypeOptions!.isNotEmpty ? bodyTypeOptions![0] : null;
    // }
    // تنظيف القيمة الواردة
    final initialBodyType = widget.bodyType?.trim();

    // تعيين القيمة الأساسية مع افتراضي
    postMotorWorld = widget.motorWorld ?? 'Light and Medium Motors';

    // الحصول على القائمة المناسبة
    bodyTypeOptions = motorWorldToBodyType[postMotorWorld] ?? [];

    // اختيار القيمة المناسبة مع معالجة حالة الأحرف
    bodyType = bodyTypeOptions?.firstWhere(
      (opt) => opt.toLowerCase() == initialBodyType?.toLowerCase(),
      orElse: () => bodyTypeOptions?.first ?? '',
    );

    print('''
    Initialization Details:
    - Received bodyType: ${widget.bodyType}
    - Cleaned bodyType: $initialBodyType
    - MotorWorld: $postMotorWorld
    - Available options: $bodyTypeOptions
    - Selected bodyType: $bodyType
  ''');

    if (widget.isAdd) {
      final cubit = AddPostCubit.get(context);
      cubit?.updateMotorWorld(postMotorWorld);
      cubit?.updateBodyType(bodyType);
    } else if (widget.isAdd == false &&
        (widget.bodyType != null || widget.motorWorld != null)) {
      // This part seems to be used for Edit mode where isAdd is false but widget values are provided
      final cubit = EditPostCubit.get(context);
      cubit?.updateMotorWorld(postMotorWorld);
      cubit?.updateBodyType(bodyType);
    }
    print("widget.bodyType ............${widget.bodyType}");
    print("widget.motorWorld ............${widget.motorWorld}");
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    SortingCubits sortCubit = SortingCubits.get(context);
    //new
    EditPostCubit? cubit2 = EditPostCubit.get(context);
    //
    String? profileBusinessCity = CacheHelper.getData(
      key: "profileBusinessCity",
    );
    print("profileBusinessCityjj...${profileBusinessCity}");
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
                "Specification Information",
                style: TextStyles.font14BlackBold(context),
              ),

              verticalSpace(6),

              if (!widget.isrental! && (profileBusinessCity != "Rental")) ...[
                ///Car Make Origin
                // widget.isAdd
                //     ? CustomDropdown(
                //         selectedValue: carMakeOriginValue,
                //         label: 'Car Make Origin',
                //         options: cubit.carMakeOriginList,
                //         onChanged: (value) {
                //           carMakeOriginValue = value;
                //         },
                //       )
                //     : InkWell(
                //         onTap: () {
                //           showMultiSelectBottomSheet(
                //             context: context,
                //             label: 'Car Make Origin',
                //             options: sortCubit.carMakeOriginList,
                //             selectedValues: sortCarMakeOrigin!,
                //             onChanged: (List<String> selected) {
                //               setState(() {
                //                 sortCarMakeOrigin = selected;
                //               });
                //               sortCubit.sortFilterAllField();
                //             },
                //           );
                //         },
                //         child: Container(
                //           padding: EdgeInsets.symmetric(
                //               horizontal: 16.w, vertical: 12.h),
                //           decoration: BoxDecoration(
                //             color: ColorsManager.moreLightGray(context),
                //             borderRadius: BorderRadius.circular(7),
                //             border: Border.all(
                //               color: ColorsManager.lighterGray(context),
                //               width: 1.3,
                //             ),
                //           ),
                //           child: Row(
                //             children: [
                //               Text(
                //                 'Car Make Origin',
                //                 style:
                //                     TextStyles.font14LightGrayRegular(context),
                //               ),
                //               const Spacer(),
                //               Text(
                //                 sortCarMakeOrigin!.isEmpty
                //                     ? 'Select Options'
                //                     : '${sortCarMakeOrigin!.contains('All') ? sortCubit.carMakeOriginList.length - 1 : sortCarMakeOrigin!.length} Selected',
                //                 style: TextStyles.font14GrayRegular(context),
                //               ),
                //               const Icon(Icons.arrow_drop_down),
                //             ],
                //           ),
                //         ),
                //       ),

                // verticalSpace(6),

                ///Regional Specs
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: regionalSpecsValue,
                        label: 'Regional Specs',
                        options: cubit.regionalSpecsList,
                        onChanged: (value) {
                          regionalSpecsValue = value;
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Regional Specs',
                            options: sortCubit.regionalSpecsList,
                            selectedValues: sortRegionalSpecs!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortRegionalSpecs = selected;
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
                                'Regional Specs',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortRegionalSpecs!.isEmpty
                                    ? 'Select Options'
                                    : '${sortRegionalSpecs!.contains('All') ? sortCubit.regionalSpecsList.length - 1 : sortRegionalSpecs!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
              ],
              verticalSpace(6),

              // ///Motor World

              // DropdownButtonFormField<String>(
              //   value: postMotorWorld,
              //   onChanged: (String? newValue) {
              //     setState(() {
              //       postMotorWorld = newValue;
              //       bodyTypeOptions = motorWorldToBodyType[postMotorWorld];
              //       bodyType = bodyTypeOptions![0]; // Reset Body Type selection
              //     });
              //     postMotorWorld = newValue!;
              //   },
              //   items: motorWorldToBodyType.keys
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
              //     labelStyle: TextStyles.font14LightGrayRegular,
              //     labelText: 'Motor World',
              //     fillColor: ColorsManager.moreLightGray,
              //     filled: true,
              //   ),
              // ),
              ///Motor World
              widget.isAdd
                  ? DropdownButtonFormField<String>(
                      initialValue: postMotorWorld,
                      onChanged: (String? newValue) {
                        setState(() {
                          postMotorWorld = newValue;
                          bodyTypeOptions =
                              motorWorldToBodyType[postMotorWorld];
                          // bodyType =
                          //     bodyTypeOptions![0]; // Reset Body Type selection
                          bodyType = bodyTypeOptions?.isNotEmpty == true
                              ? bodyTypeOptions![0]
                              : null;
                        });
                        postMotorWorld = newValue!;
                        // ✅ التحقق من أن القيمة موجودة
                        if (widget.isAdd) {
                          AddPostCubit.get(context)?.updateMotorWorld(newValue);
                          EditPostCubit.get(
                            context,
                          )?.updateMotorWorld(newValue);
                        } else {
                          EditPostCubit.get(
                            context,
                          )?.updateMotorWorld(newValue);
                        }
                      },
                      items: motorWorldToBodyType.keys
                          .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          })
                          .toList(),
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
                        labelText: 'Motor World',
                        fillColor: ColorsManager.moreLightGray(context),
                        filled: true,
                      ),
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Motor World',
                          options: [
                            "All",
                            ...motorWorldToBodyType.keys.toList(),
                          ],
                          selectedValues: sortMotorWord!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortMotorWord = selected;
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
                              'Motor World',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortMotorWord!.isEmpty
                                  ? 'Select Options'
                                  : '${sortMotorWord!.contains('All') ? motorWorldToBodyType.keys.length : sortMotorWord!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Body Type
              widget.isAdd
                  ? DropdownButtonFormField<String>(
                      initialValue: bodyType,
                      onChanged: (String? newValue) {
                        setState(() {
                          print("${newValue}");
                          bodyType = newValue!;
                        });
                        bodyType = newValue!;
                        //new
                        bodyTypeValue = newValue;
                        // cubit2?.updateBodyType(newValue);

                        if (widget.isAdd) {
                          AddPostCubit.get(context)?.updateBodyType(newValue);
                          EditPostCubit.get(context)?.updateBodyType(newValue);
                        } else {
                          EditPostCubit.get(context)?.updateBodyType(newValue);
                        }
                        //
                      },
                      items: bodyTypeOptions?.map<DropdownMenuItem<String>>((
                        String value,
                      ) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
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
                        labelText: 'Body Type',
                        fillColor: ColorsManager.moreLightGray(context),
                        filled: true,
                      ),
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Body Type',
                          options: sortCubit.bodyTypeList,
                          selectedValues: sortBodyCategory!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortBodyCategory = selected;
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
                              'Body Type',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortBodyCategory!.isEmpty
                                  ? 'Select Options'
                                  : '${sortBodyCategory!.contains('All') ? sortCubit.bodyTypeList.length - 1 : sortBodyCategory!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              // ///Specs Trim
              // widget.isAdd
              //     ? CustomDropdown(
              //         selectedValue: specsTrimValue,
              //         label: 'Specs Trim',
              //         options: cubit.specsTrimList,
              //         onChanged: (value) {
              //           setState(() {
              //             specsTrimValue = value;
              //           });
              //         },
              //       )
              //     : InkWell(
              //         onTap: () {
              //           showMultiSelectBottomSheet(
              //             context: context,
              //             label: 'Specs Trim',
              //             options: sortCubit.specsTrimList,
              //             selectedValues: sortSpecsTrim!,
              //             onChanged: (List<String> selected) {
              //               setState(() {
              //                 sortSpecsTrim = selected;
              //               });
              //               sortCubit.sortFilterAllField();
              //             },
              //           );
              //         },
              //         child: Container(
              //           padding: EdgeInsets.symmetric(
              //               horizontal: 16.w, vertical: 12.h),
              //           decoration: BoxDecoration(
              //             color: ColorsManager.moreLightGray(context),
              //             borderRadius: BorderRadius.circular(7),
              //             border: Border.all(
              //               color: ColorsManager.lighterGray(context),
              //               width: 1.3,
              //             ),
              //           ),
              //           child: Row(
              //             children: [
              //               Text(
              //                 'Specs Trim',
              //                 style: TextStyles.font14LightGrayRegular(context),
              //               ),
              //               const Spacer(),
              //               Text(
              //                 sortSpecsTrim!.isEmpty
              //                     ? 'Select Options'
              //                     : '${sortSpecsTrim!.contains('All') ? sortCubit.specsTrimList.length - 1 : sortSpecsTrim!.length} Selected',
              //                 style: TextStyles.font14GrayRegular(context),
              //               ),
              //               const Icon(Icons.arrow_drop_down),
              //             ],
              //           ),
              //         ),
              //       ),

              // DropdownButtonFormField<String>(
              //   value: cubit.specsTrimValueController.text.isNotEmpty
              //       ? cubit.specsTrimValue
              //       : null,
              //   onChanged: (String? newValue) {
              //     // Update the selected value
              //     cubit.specsTrimValueController.text = newValue ?? '';
              //   },
              //   items: cubit.specsTrimList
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
              //     labelStyle: TextStyles.font14LightGrayRegular,
              //     labelText: 'Specs Trim',
              //     fillColor: ColorsManager.moreLightGray,
              //     filled: true,
              //   ),
              // ),
              verticalSpace(6),

              // Row(
              //   children: [
              //     ///Internal Color
              //     Expanded(
              //       child: widget.isAdd
              //           ? CustomDropdown(
              //               selectedValue: IntColorValue,
              //               label: 'Internal Color',
              //               options: cubit.IntColorList,
              //               onChanged: (value) {
              //                 setState(() {
              //                   IntColorValue = value;
              //                 });
              //               },
              //             )
              //           : InkWell(
              //               onTap: () {
              //                 showMultiSelectBottomSheet(
              //                   context: context,
              //                   label: 'Internal Color',
              //                   options: sortCubit.IntColorList,
              //                   selectedValues: sortIntColor!,
              //                   onChanged: (List<String> selected) {
              //                     setState(() {
              //                       sortIntColor = selected;
              //                     });
              //                     sortCubit.sortFilterAllField();
              //                   },
              //                 );
              //               },
              //               child: Container(
              //                 padding: EdgeInsets.symmetric(
              //                     horizontal: 16.w, vertical: 12.h),
              //                 decoration: BoxDecoration(
              //                   color: ColorsManager.moreLightGray,
              //                   borderRadius: BorderRadius.circular(16.r),
              //                   border: Border.all(
              //                     color: ColorsManager.lighterGray,
              //                     width: 1.3,
              //                   ),
              //                 ),
              //                 child: Row(
              //                   children: [
              //                     Text(
              //                       'Internal Color',
              //                       style: TextStyles.font14LightGrayRegular,
              //                     ),
              //                     const Spacer(),
              //                     Text(
              //                       sortIntColor!.isEmpty
              //                           ? 'Select Options'
              //                           : '${sortIntColor!.contains('All') ? sortCubit.IntColorList.length - 1 : sortIntColor!.length} Selected',
              //                       style: TextStyles.font14GrayRegular,
              //                     ),
              //                     const Icon(Icons.arrow_drop_down),
              //                   ],
              //                 ),
              //               ),
              //             ),
              //     ),

              //     horizontalSpace(5),

              //     ///External Color
              //     Expanded(
              //       child: widget.isAdd
              //           ? CustomDropdown(
              //               selectedValue: ExtColorValue,
              //               label: 'External Color',
              //               options: cubit.ExtColorList,
              //               onChanged: (value) {
              //                 setState(() {
              //                   ExtColorValue = value;
              //                 });
              //               },
              //             )
              //           : InkWell(
              //               onTap: () {
              //                 showMultiSelectBottomSheet(
              //                   context: context,
              //                   label: 'External Color',
              //                   options: sortCubit.ExtColorList,
              //                   selectedValues: sortExtColor!,
              //                   onChanged: (List<String> selected) {
              //                     setState(() {
              //                       sortExtColor = selected;
              //                     });
              //                     sortCubit.sortFilterAllField();
              //                   },
              //                 );
              //               },
              //               child: Container(
              //                 padding: EdgeInsets.symmetric(
              //                     horizontal: 16.w, vertical: 12.h),
              //                 decoration: BoxDecoration(
              //                   color: ColorsManager.moreLightGray,
              //                   borderRadius: BorderRadius.circular(16.r),
              //                   border: Border.all(
              //                     color: ColorsManager.lighterGray,
              //                     width: 1.3,
              //                   ),
              //                 ),
              //                 child: Row(
              //                   children: [
              //                     Text(
              //                       'External Color',
              //                       style: TextStyles.font14LightGrayRegular,
              //                     ),
              //                     const Spacer(),
              //                     Text(
              //                       sortExtColor!.isEmpty
              //                           ? 'Select Options'
              //                           : '${sortExtColor!.contains('All') ? sortCubit.ExtColorList.length - 1 : sortExtColor!.length} Selected',
              //                       style: TextStyles.font14GrayRegular,
              //                     ),
              //                     const Icon(Icons.arrow_drop_down),
              //                   ],
              //                 ),
              //               ),
              //             ),
              //     ),
              //   ],
              // ),
              Row(
                children: [
                  /// Internal Color
                  Expanded(
                    child: widget.isAdd
                        ? CustomDropdown(
                            selectedValue: IntColorValue,
                            label: 'Int. Color', // Shortened label
                            options: cubit.IntColorList,
                            onChanged: (value) =>
                                setState(() => IntColorValue = value),
                          )
                        : InkWell(
                            onTap: () => showMultiSelectBottomSheet(
                              context: context,
                              label: 'Internal Color',
                              options: sortCubit.IntColorList,
                              selectedValues: sortIntColor ?? [],
                              onChanged: (selected) {
                                setState(() => sortIntColor = selected);
                                sortCubit.sortFilterAllField();
                              },
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w, // Reduced from 16.w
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
                                    'Int. Color', // Shortened label
                                    style: TextStyles.font14LightGrayRegular(
                                      context,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    sortIntColor?.isEmpty ?? true
                                        ? 'Select'
                                        : '${sortIntColor!.contains('All') ? sortCubit.IntColorList.length - 1 : sortIntColor!.length}',
                                    style: TextStyles.font12GrayRegular(
                                      context,
                                    ), // Smaller font
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    size: 20,
                                  ), // Smaller icon
                                ],
                              ),
                            ),
                          ),
                  ),

                  horizontalSpace(2), // Reduced from 5
                  /// External Color
                  Expanded(
                    child: widget.isAdd
                        ? CustomDropdown(
                            selectedValue: ExtColorValue,
                            label: 'Ext. Color', // Shortened label
                            options: cubit.ExtColorList,
                            onChanged: (value) =>
                                setState(() => ExtColorValue = value),
                          )
                        : InkWell(
                            onTap: () => showMultiSelectBottomSheet(
                              context: context,
                              label: 'External Color',
                              options: sortCubit.ExtColorList,
                              selectedValues: sortExtColor ?? [],
                              onChanged: (selected) {
                                setState(() => sortExtColor = selected);
                                sortCubit.sortFilterAllField();
                              },
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w, // Reduced from 16.w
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
                                    'Ext. Color', // Shortened label
                                    style: TextStyles.font14LightGrayRegular(
                                      context,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    sortExtColor?.isEmpty ?? true
                                        ? 'Select'
                                        : '${sortExtColor!.contains('All') ? sortCubit.ExtColorList.length - 1 : sortExtColor!.length}',
                                    style: TextStyles.font12GrayRegular(
                                      context,
                                    ), // Smaller font
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    size: 20,
                                  ), // Smaller icon
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),

              ///Steering Side
              if (!widget.isrental! && (profileBusinessCity != "Rental")) ...[
                verticalSpace(6),
                widget.isAdd
                    ? CustomDropdown(
                        selectedValue: steeringSideValue,
                        label: 'Steering Side',
                        options: cubit.steeringSideList,
                        onChanged: (value) {
                          setState(() {
                            steeringSideValue = value;
                          });
                        },
                      )
                    : InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Steering Side',
                            options: sortCubit.steeringSideList,
                            selectedValues: sortSteeringSide!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortSteeringSide = selected;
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
                                'Steering Side',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortSteeringSide!.isEmpty
                                    ? 'Select Options'
                                    : '${sortSteeringSide!.contains('All') ? sortCubit.steeringSideList.length - 1 : sortSteeringSide!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
              ],

              verticalSpace(6),

              ///Doors
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: doorsValue,
                      label: "Doors",
                      options: cubit.doorsList,
                      onChanged: (value) {
                        doorsValue = value;
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Doors',
                          options: sortCubit.doorsList,
                          selectedValues: sortDoors!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortDoors = selected;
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
                              'Doors',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortDoors!.isEmpty
                                  ? 'Select Options'
                                  : '${sortDoors!.contains('All') ? sortCubit.doorsList.length - 1 : sortDoors!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              ///Seats
              widget.isAdd
                  ? CustomDropdown(
                      selectedValue: seatsValue,
                      label: "Seats",
                      options: cubit.seatsList,
                      onChanged: (value) {
                        seatsValue = value;
                      },
                    )
                  : InkWell(
                      onTap: () {
                        showMultiSelectBottomSheet(
                          context: context,
                          label: 'Seats',
                          options: sortCubit.seatsList,
                          selectedValues: sortSeats!,
                          onChanged: (List<String> selected) {
                            setState(() {
                              sortSeats = selected;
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
                              'Seats',
                              style: TextStyles.font14LightGrayRegular(context),
                            ),
                            const Spacer(),
                            Text(
                              sortSeats!.isEmpty
                                  ? 'Select Options'
                                  : '${sortSeats!.contains('All') ? sortCubit.seatsList.length - 1 : sortSeats!.length} Selected',
                              style: TextStyles.font14GrayRegular(context),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

              verticalSpace(6),

              // ///Sun Roof
              // widget.isAdd
              //     ? CustomDropdown(
              //         selectedValue: sunRoofValue,
              //         label: "Sun Roof",
              //         options: cubit.sunRoofList,
              //         onChanged: (value) {
              //           sunRoofValue = value;
              //         })
              //     : InkWell(
              //         onTap: () {
              //           showMultiSelectBottomSheet(
              //             context: context,
              //             label: 'Sun Roof',
              //             options: sortCubit.sunRoofList,
              //             selectedValues: sortSunRoof!,
              //             onChanged: (List<String> selected) {
              //               setState(() {
              //                 sortSunRoof = selected;
              //               });
              //               sortCubit.sortFilterAllField();
              //             },
              //           );
              //         },
              //         child: Container(
              //           padding: EdgeInsets.symmetric(
              //               horizontal: 16.w, vertical: 12.h),
              //           decoration: BoxDecoration(
              //             color: ColorsManager.moreLightGray(context),
              //             borderRadius: BorderRadius.circular(7),
              //             border: Border.all(
              //               color: ColorsManager.lighterGray(context),
              //               width: 1.3,
              //             ),
              //           ),
              //           child: Row(
              //             children: [
              //               Text(
              //                 'Sun Roof',
              //                 style: TextStyles.font14LightGrayRegular(context),
              //               ),
              //               const Spacer(),
              //               Text(
              //                 sortSunRoof!.isEmpty
              //                     ? 'Select Options'
              //                     : '${sortSunRoof!.contains('All') ? sortCubit.sunRoofList.length - 1 : sortSunRoof!.length} Selected',
              //                 style: TextStyles.font14GrayRegular(context),
              //               ),
              //               const Icon(Icons.arrow_drop_down),
              //             ],
              //           ),
              //         ),
              //       ),

              // verticalSpace(6),
              // DropDownButtonList(
              //     list: cubit.VehicleCategoryList,
              //     listValue: cubit.VehicleCategoryValue,
              //     lableText: 'Vehicle Category'),
              // verticalSpace(6),
              // DropDownButtonList(
              //     list:cubit.SpecsTrimList,
              //     listValue:cubit.SpecsTrimValue,
              //     lableText: 'Specs Trim'),
              // verticalSpace(6),

              ///Body Conversation

              // widget.isAdd
              //     ? CustomDropdown(
              //         selectedValue: ConversationBodyValue,
              //         label: 'Body Conversation',
              //         options: cubit.ConversationBodyList,
              //         onChanged: (value) {
              //           ConversationBodyValue = value;
              //           EditPostCubit.get(context)
              //               ?.updateConversationBody(value);
              //           AddPostCubit.get(context)
              //               ?.updateConversationBody(value);
              //         })
              //     : InkWell(
              //         onTap: () {
              //           showMultiSelectBottomSheet(
              //             context: context,
              //             label: 'Body Conversation',
              //             options: sortCubit.ConversationBodyList,
              //             selectedValues: sortConversionBody!,
              //             onChanged: (List<String> selected) {
              //               setState(() {
              //                 sortConversionBody = selected;
              //               });
              //               sortCubit.sortFilterAllField();
              //             },
              //           );
              //         },
              //         child: Container(
              //           padding: EdgeInsets.symmetric(
              //               horizontal: 16.w, vertical: 12.h),
              //           decoration: BoxDecoration(
              //             color: ColorsManager.moreLightGray(context),
              //             borderRadius: BorderRadius.circular(7),
              //             border: Border.all(
              //               color: ColorsManager.lighterGray(context),
              //               width: 1.3,
              //             ),
              //           ),
              //           child: Row(
              //             children: [
              //               Text(
              //                 'Body Conversation',
              //                 style: TextStyles.font14LightGrayRegular(context),
              //               ),
              //               const Spacer(),
              //               Text(
              //                 sortConversionBody!.isEmpty
              //                     ? 'Select Options'
              //                     : '${sortConversionBody!.contains('All') ? sortCubit.ConversationBodyList.length - 1 : sortConversionBody!.length} Selected',
              //                 style: TextStyles.font14GrayRegular(context),
              //               ),
              //               const Icon(Icons.arrow_drop_down),
              //             ],
              //           ),
              //         ),
              //       ),
            ],
          ),
        ),
      ),
    );
  }
}
