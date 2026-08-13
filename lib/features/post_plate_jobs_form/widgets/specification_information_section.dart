import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/post_form_option_labels.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../../generated/l10n.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';

/// Specification Information section widget used by BOTH Add and Edit Post.
class SpecificationInformationSection extends StatefulWidget {
  final String? bodyType;
  final String? motorWorld;
  final bool isRental;
  final Map<String, dynamic> config;
  final String postType;
  final bool isEdit;

  const SpecificationInformationSection({
    super.key,
    this.bodyType,
    this.motorWorld,
    this.isRental = false,
    this.config = const {},
    required this.postType,
    this.isEdit = false,
  });

  @override
  State<SpecificationInformationSection> createState() =>
      _SpecificationInformationSectionState();
}

class _SpecificationInformationSectionState
    extends State<SpecificationInformationSection> {
  List<String>? bodyTypeOptions;

  bool _hideIfEmpty(dynamic value) {
    if (!widget.isEdit) return false;
    if (value == null) return true;
    if (value is String && value.isEmpty) return true;
    if (value is List && value.isEmpty) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    BasePostFormCubit? cubit;
    try {
      cubit = context.read<BasePostFormCubit>();
    } catch (_) {}

    // For edit flow: cubit values may be set from initializeDataFromPost, OR
    // they may be null if initState runs before cubit populates them.
    // Fall back to widget props (bodyType/motorWorld) in that case.
    final resolvedMotorWorld = cubit?.motorWorldValue ?? widget.motorWorld;
    final resolvedBodyType = cubit?.bodyTypeValue ?? widget.bodyType?.trim();

    if (resolvedMotorWorld != null) {
      bodyTypeOptions =
          PostFormConstants.motorWorldToBodyType[resolvedMotorWorld] ?? [];
    }

    // Sync back to cubit if it doesn't have the values yet (edit flow)
    if (cubit != null && resolvedMotorWorld != null) {
      if (cubit.motorWorldValue == null) {
        cubit.updateMotorWorld(resolvedMotorWorld);
      }
      if (cubit.bodyTypeValue == null && resolvedBodyType != null) {
        // Match against available options
        final matched = bodyTypeOptions?.firstWhere(
          (opt) => opt.toLowerCase() == resolvedBodyType.toLowerCase(),
          orElse: () => '',
        );
        if (matched != null && matched.isNotEmpty) {
          cubit.updateBodyType(matched);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BasePostFormCubit>();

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
                S.of(context).specificationInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              // if (widget.config['showCarMakeOrigin'] == true && !_hideIfEmpty(cubit.carMakeOriginValue)) ...[
              //   CustomDropdown(
              //     selectedValue: cubit.carMakeOriginValue,
              //     label: S.of(context).carMakeOrigin,
              //     options: PostFormConstants.carMakeOriginList,
              //     onChanged: (value) {
              //       cubit.updateCarMakeOrigin(value);
              //     },
              //   ),
              //   verticalSpace(6),
              // ],
              if (widget.config['showRegionalSpecs'] == true &&
                  !_hideIfEmpty(cubit.regionalSpecsValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.regionalSpecsValue,
                  label: S.of(context).regionalSpecs,
                  options: PostFormConstants.regionalSpecsList,
                  onChanged: (value) {
                    cubit.updateRegionalSpecs(value);
                  },
                ),
                verticalSpace(6),
              ],

              // if (!_hideIfEmpty(cubit.motorWorldValue)) ...[
              //   DropdownButtonFormField<String>(
              //     // initialValue: cubit.motorWorldValue,
              //     // onChanged: (String? newValue) {
              //     //   if (newValue != null) {
              //     //     cubit.updateMotorWorld(newValue);
              //     //     setState(() {
              //     //       bodyTypeOptions =
              //     //           PostFormConstants.motorWorldToBodyType[newValue];
              //     //       cubit.updateBodyType(null);
              //     //     });
              //     //   }
              //     // },
              //     // items: PostFormConstants.motorWorldToBodyType.keys
              //     //     .map<DropdownMenuItem<String>>((String value) {
              //     //   return DropdownMenuItem<String>(
              //     //     value: value,
              //     //     child: Text(value),
              //     //   );
              //     // }).toList(),
              //     initialValue: cubit.motorWorldValue,
              //     onChanged: (String? newValue) {
              //       if (newValue != null) {
              //         cubit.updateMotorWorld(newValue);
              //         setState(() {
              //           bodyTypeOptions =
              //               PostFormConstants.motorWorldToBodyType[newValue];
              //           cubit.updateBodyType(null);
              //         });
              //       }
              //     },
              //     items: PostFormConstants.motorWorldToBodyType.keys
              //         .map<DropdownMenuItem<String>>((String value) {
              //           return DropdownMenuItem<String>(
              //             value: value, // raw English value — untouched
              //             child: Text(
              //               PostFormOptionLabels.translate(context, value),
              //             ),
              //           );
              //         })
              //         .toList(),
              //     selectedItemBuilder: (context) {
              //       return PostFormConstants.motorWorldToBodyType.keys.map((
              //         value,
              //       ) {
              //         return Align(
              //           alignment: Alignment.centerLeft,
              //           child: Text(
              //             PostFormOptionLabels.translate(context, value),
              //             style: TextStyles.font14DarkBlueMedium(context),
              //             overflow: TextOverflow.ellipsis,
              //           ),
              //         );
              //       }).toList();
              //     },
              //     style: TextStyles.font14DarkBlueMedium(context),
              //     decoration: InputDecoration(
              //       isDense: true,
              //       contentPadding: EdgeInsets.symmetric(
              //         horizontal: 20.w,
              //         vertical: 12.h,
              //       ),
              //       focusedBorder: OutlineInputBorder(
              //         borderSide: BorderSide(
              //           color: ColorsManager.mainBlue(context),
              //           width: 1.3,
              //         ),
              //         borderRadius: BorderRadius.circular(7),
              //       ),
              //       enabledBorder: OutlineInputBorder(
              //         borderSide: BorderSide(
              //           color: ColorsManager.lighterGray(
              //             context,
              //           ).withAlpha(255),
              //           width: 1.3,
              //         ),
              //         borderRadius: BorderRadius.circular(7),
              //       ),
              //       labelStyle: TextStyles.font14LightGrayRegular(context),
              //       labelText: S.of(context).motorWorld,
              //       fillColor: ColorsManager.moreLightGray(context),
              //       filled: true,
              //     ),
              //   ),
              //   verticalSpace(6),
              // ],
              if (!_hideIfEmpty(cubit.motorWorldValue)) ...[
                Builder(
                  builder: (context) {
                    final currentLabel = cubit.motorWorldValue != null
                        ? PostFormOptionLabels.translate(
                            context,
                            cubit.motorWorldValue!,
                          )
                        : null;
                    return InkWell(
                      borderRadius: BorderRadius.circular(7),
                      onTap: () async {
                        final selected =
                            await showAppSingleSelectBottomSheet<String>(
                              context: context,
                              label: S.of(context).motorWorld,
                              options: PostFormConstants
                                  .motorWorldToBodyType
                                  .keys
                                  .map(
                                    (value) =>
                                        AppSingleSelectSheetOption<String>(
                                          value: value,
                                          label: PostFormOptionLabels.translate(
                                            context,
                                            value,
                                          ),
                                          isSelected:
                                              value == cubit.motorWorldValue,
                                        ),
                                  )
                                  .toList(),
                            );
                        if (selected != null) {
                          cubit.updateMotorWorld(selected);
                          setState(() {
                            bodyTypeOptions = PostFormConstants
                                .motorWorldToBodyType[selected];
                            cubit.updateBodyType(null);
                          });
                        }
                      },
                      child: InputDecorator(
                        isEmpty: currentLabel == null,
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
                              color: ColorsManager.lighterGray(
                                context,
                              ).withAlpha(255),
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          labelStyle: TextStyles.font14LightGrayRegular(
                            context,
                          ),
                          labelText: S.of(context).motorWorld,
                          fillColor: ColorsManager.moreLightGray(context),
                          filled: true,
                          suffixIcon: Icon(
                            Icons.arrow_drop_down,
                            color: ColorsManager.deepGold(context),
                          ),
                        ),
                        child: currentLabel != null
                            ? Text(
                                currentLabel,
                                style: TextStyles.font14DarkBlueMedium(context),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              )
                            : null,
                      ),
                    );
                  },
                ),
                verticalSpace(6),
              ],

              if (!_hideIfEmpty(cubit.bodyTypeValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.bodyTypeValue,
                  label: S.of(context).bodyType,
                  options: bodyTypeOptions ?? PostFormConstants.bodyTypeList,
                  optionLabelBuilder: PostFormOptionLabels.translate,

                  onChanged: (value) {
                    cubit.updateBodyType(value);
                  },
                ),
                verticalSpace(6),
              ],

              // if (!_hideIfEmpty(cubit.specsTrimValue)) ...[
              //   CustomDropdown(
              //     selectedValue: cubit.specsTrimValue,
              //     label: S.of(context).specsTrim,
              //     options: PostFormConstants.specsTrimList,
              //     onChanged: (value) => cubit.updateSpecsTrim(value),
              //   ),
              //   verticalSpace(6),
              // ],

              // Interior Color & Exterior Color - one row
              if (!_hideIfEmpty(cubit.intColorValue) ||
                  !_hideIfEmpty(cubit.extColorValue)) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_hideIfEmpty(cubit.intColorValue))
                      Expanded(
                        child: CustomDropdown(
                          selectedValue: cubit.intColorValue,
                          label: S.of(context).interiorColor,
                          options: PostFormConstants.intColorList,
                          optionLabelBuilder: PostFormOptionLabels.translate,

                          onChanged: (value) => cubit.updateIntColor(value),
                        ),
                      ),
                    if (!_hideIfEmpty(cubit.intColorValue) &&
                        !_hideIfEmpty(cubit.extColorValue))
                      horizontalSpace(8),
                    if (!_hideIfEmpty(cubit.extColorValue))
                      Expanded(
                        child: CustomDropdown(
                          selectedValue: cubit.extColorValue,
                          label: S.of(context).exteriorColor,
                          options: PostFormConstants.extColorList,
                          optionLabelBuilder: PostFormOptionLabels.translate,

                          onChanged: (value) => cubit.updateExtColor(value),
                        ),
                      ),
                  ],
                ),
                verticalSpace(6),
              ],

              if (widget.config['showSteeringSide'] == true &&
                  !_hideIfEmpty(cubit.steeringSideValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.steeringSideValue,
                  label: S.of(context).steeringSide,
                  options: PostFormConstants.steeringSideList,
                  onChanged: (value) => cubit.updateSteeringSide(value),
                ),
                verticalSpace(6),
              ],

              if (!_hideIfEmpty(cubit.doorsValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.doorsValue,
                  label: S.of(context).doors,
                  options: PostFormConstants.doorsList,
                  onChanged: (value) => cubit.updateDoors(value),
                ),
                verticalSpace(6),
              ],

              if (!_hideIfEmpty(cubit.seatsValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.seatsValue,
                  label: S.of(context).seats,
                  options: PostFormConstants.seatsList,
                  onChanged: (value) => cubit.updateSeats(value),
                ),
                verticalSpace(6),
              ],

              // if (!_hideIfEmpty(cubit.sunRoofValue)) ...[
              //   CustomDropdown(
              //     selectedValue: cubit.sunRoofValue,
              //     label: S.of(context).sunRoof,
              //     options: PostFormConstants.sunRoofList,
              //     onChanged: (value) => cubit.updateSunRoof(value),
              //   ),
              //   verticalSpace(6),
              // ],

              // if (!_hideIfEmpty(cubit.conversationBodyValue)) ...[
              //   CustomDropdown(
              //     selectedValue: cubit.conversationBodyValue,
              //     label: S.of(context).conversionBody,
              //     options: PostFormConstants.conversationBodyList,
              //     onChanged: (value) => cubit.updateConversationBody(value),
              //   ),
              //   verticalSpace(6),
              // ],
            ],
          ),
        ),
      ),
    );
  }
}
