// import 'package:damarota_new/core/theming/colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../../../core/helpers/post_form_option_labels.dart';
// import '../../../core/helpers/spacing.dart';
// import '../../../core/shared_constants.dart';
// import '../../../core/theming/styles.dart';
// import '../../../core/widgets/drop_down_button_list.dart';
// import '../../../generated/l10n.dart';
// import '../cubit/base_post_form_cubit.dart';
// import '../data/post_form_constants.dart';
// import 'mileage_slider.dart';

// /// Technical Information section widget used by BOTH Add and Edit Post screens.
// /// Reads/writes via [BasePostFormCubit] -- no isEdite flag needed.
// class TechnicalInformationSection extends StatefulWidget {
//   const TechnicalInformationSection({
//     super.key,
//     this.isRental = false,
//     this.config = const {},
//     this.postType,
//     this.showCondition = false,
//     this.isEdit = false,
//   });

//   final bool isRental;
//   final Map<String, dynamic> config;
//   final String? postType;
//   final bool showCondition;
//   final bool isEdit;

//   @override
//   State<TechnicalInformationSection> createState() =>
//       _TechnicalInformationSectionState();
// }

// class _TechnicalInformationSectionState
//     extends State<TechnicalInformationSection> {
//   bool _hideIfEmpty(dynamic value) {
//     if (!widget.isEdit) return false;
//     if (value == null) return true;
//     if (value is String && value.isEmpty) return true;
//     if (value is List && value.isEmpty) return true;
//     return false;
//   }

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cubit = context.watch<BasePostFormCubit>();

//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 2.0.w),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Theme.of(context).scaffoldBackgroundColor,
//           borderRadius: BorderRadius.circular(7),
//         ),
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 S.of(context).technicalInformation,
//                 style: TextStyles.font14BlackBold(context),
//               ),
//               verticalSpace(6),

//               // Fuel
//               if (!_hideIfEmpty(cubit.fuelValue)) ...[
//                 CustomDropdown(
//                   selectedValue: cubit.fuelValue,
//                   label: S.of(context).fuel,
//                   options: PostFormConstants.fuelList,
//                   optionLabelBuilder: PostFormOptionLabels.translate,
//                   // validator: (value) {
//                   //   if (value == null || value.isEmpty) {
//                   //     return 'Please select fuel type';
//                   //   }
//                   //   return null;
//                   // },
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return S.of(context).pleaseSelectFuelType;
//                     }
//                     return null;
//                   },

//                   onChanged: (value) {
//                     cubit.updateFuelValue(value);
//                     if ((value ?? '').toLowerCase() == 'electric') {
//                       cubit.updateEngineAspiratedValue(null);
//                       cubit.updateLittersValue(null);
//                       cubit.updateCylinderValue(null);
//                     }
//                   },
//                 ),
//                 verticalSpace(6),
//               ],

//               // Transmission
//               if (!_hideIfEmpty(cubit.transmissionValue)) ...[
//                 CustomDropdown(
//                   selectedValue: cubit.transmissionValue,
//                   label: S.of(context).transmission,
//                   options: PostFormConstants.transmissionList,
//                   onChanged: (value) => cubit.updateTransmissionValue(value),
//                 ),
//                 verticalSpace(6),
//               ],

//               // Drive System
//               if (!_hideIfEmpty(cubit.driveSystemValue)) ...[
//                 CustomDropdown(
//                   selectedValue: cubit.driveSystemValue,
//                   label: S.of(context).driveSystem,
//                   options: PostFormConstants.driveSystemList,
//                   onChanged: (value) => cubit.updateDriveSystemValue(value),
//                 ),
//                 verticalSpace(6),
//               ],

//               if ((cubit.fuelValue ?? '').toLowerCase() != 'electric') ...[
//                 // Engine Aspirated
//                 // if (!_hideIfEmpty(cubit.engineAspiratedValue)) ...[
//                 //   CustomDropdown(
//                 //     selectedValue: cubit.engineAspiratedValue,
//                 //     label: S.of(context).engineAspirated,
//                 //     options: PostFormConstants.engineAspiratedList,
//                 //     optionLabelBuilder: PostFormOptionLabels.translate,

//                 //     onChanged: (value) =>
//                 //         cubit.updateEngineAspiratedValue(value),
//                 //   ),
//                 //   verticalSpace(6),
//                 // ],

//                 // Litters
//                 // if (!_hideIfEmpty(cubit.littersValue)) ...[
//                 //   CustomDropdown(
//                 //     selectedValue: cubit.littersValue,
//                 //     label: S.of(context).litters,
//                 //     options: Constants.littersList,
//                 //     onChanged: (value) => cubit.updateLittersValue(value),
//                 //   ),
//                 //   verticalSpace(6),
//                 // ],

//                 // Cylinder
//                 if (!_hideIfEmpty(cubit.cylinderValue)) ...[
//                   CustomDropdown(
//                     selectedValue: cubit.cylinderValue,
//                     label: S.of(context).cylinder,
//                     options: PostFormConstants.cylinderList,
//                     onChanged: (value) => cubit.updateCylinderValue(value),
//                   ),
//                   verticalSpace(6),
//                 ],
//               ],

//               // Kms/Mile + Mileage block — hidden entirely when mileageLabel == false (e.g. rent)
//               if (widget.config['mileageLabel'] != false) ...[
//                 if (!_hideIfEmpty(cubit.kilometresValue)) ...[
//                   CustomDropdown(
//                     selectedValue: cubit.kilometresValue,
//                     label: S.of(context).kilometresMiles,
//                     options: PostFormConstants.kilometresList,
//                     onChanged: (value) => cubit.updateKilometresValue(value),
//                   ),
//                   verticalSpace(6),
//                 ],

//                 // Mileage: slider for Used/Damage, static 'Zero' display for New
//                 if (widget.config['showMileageValue'] == true ||
//                     cubit.carConditionValue == 'Used' ||
//                     cubit.carConditionValue == 'Damage')
//                   MileageSlider(
//                     label: S.of(context).mileage,
//                     unit: cubit.kilometresValue ?? 'Kms',
//                     value:
//                         double.tryParse(
//                           cubit.kmOrMileController?.text ?? '0',
//                         ) ??
//                         0,
//                     onChanged: (val) {
//                       cubit.kmOrMileController?.text = val.toInt().toString();
//                       setState(() {});
//                     },
//                   )
//                 else if (!_hideIfEmpty(cubit.kilometresValue)) ...[
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         S.of(context).mileage,
//                         style: TextStyle(
//                           fontSize: 12.sp,
//                           fontWeight: FontWeight.w600,
//                           color: ColorsManager.primaryText(context),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 12,
//                         ),
//                         decoration: BoxDecoration(
//                           // color: ,
//                           border: Border.all(color: const Color(0xFFEDEDED)),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           // 'Zero ${cubit.kilometresValue ?? 'Kms'}',
//                           '${S.of(context).zero} ${PostFormOptionLabels.translate(context, cubit.kilometresValue ?? 'Kms')}',

//                           style: const TextStyle(
//                             fontSize: 14,
//                             // color: Color(0xFF242424),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/post_form_option_labels.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../../generated/l10n.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';
import 'mileage_slider.dart';

/// ✅ فورماتر بيضيف فاصلة الآلاف "لايف" أثناء الكتابة نفسها
class _ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(',', '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final formatted = digitsOnly.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Technical Information section widget used by BOTH Add and Edit Post screens.
/// Reads/writes via [BasePostFormCubit] -- no isEdite flag needed.
class TechnicalInformationSection extends StatefulWidget {
  const TechnicalInformationSection({
    super.key,
    this.isRental = false,
    this.config = const {},
    this.postType,
    this.showCondition = false,
    this.isEdit = false,
  });

  final bool isRental;
  final Map<String, dynamic> config;
  final String? postType;
  final bool showCondition;
  final bool isEdit;

  @override
  State<TechnicalInformationSection> createState() =>
      _TechnicalInformationSectionState();
}

class _TechnicalInformationSectionState
    extends State<TechnicalInformationSection> {
  // كنترولر عرض فقط — القيمة الخام (بدون فواصل) فاضلة في cubit.kmOrMileController
  late TextEditingController _mileageDisplayController;

  bool _hideIfEmpty(dynamic value) {
    if (!widget.isEdit) return false;
    if (value == null) return true;
    if (value is String && value.isEmpty) return true;
    if (value is List && value.isEmpty) return true;
    return false;
  }

  String _formatWithCommas(String digitsOnly) {
    if (digitsOnly.isEmpty) return '';
    return digitsOnly.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  void initState() {
    super.initState();
    _mileageDisplayController = TextEditingController();
  }

  @override
  void dispose() {
    _mileageDisplayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BasePostFormCubit>();

    // مزامنة العرض مع القيمة الخام الحالية في الكوبت في كل build
    final rawText = cubit.kmOrMileController?.text ?? '';
    final formattedText = _formatWithCommas(rawText);
    if (_mileageDisplayController.text != formattedText) {
      _mileageDisplayController.value = TextEditingValue(
        text: formattedText,
        selection: TextSelection.collapsed(offset: formattedText.length),
      );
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
                S.of(context).technicalInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              // Fuel
              if (!_hideIfEmpty(cubit.fuelValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.fuelValue,
                  label: S.of(context).fuel,
                  options: PostFormConstants.fuelList,
                  optionLabelBuilder: PostFormOptionLabels.translate,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return S.of(context).pleaseSelectFuelType;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    cubit.updateFuelValue(value);
                    if ((value ?? '').toLowerCase() == 'electric') {
                      cubit.updateEngineAspiratedValue(null);
                      cubit.updateLittersValue(null);
                      cubit.updateCylinderValue(null);
                    }
                  },
                ),
                verticalSpace(6),
              ],

              // Transmission
              if (!_hideIfEmpty(cubit.transmissionValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.transmissionValue,
                  label: S.of(context).transmission,
                  options: PostFormConstants.transmissionList,
                  onChanged: (value) => cubit.updateTransmissionValue(value),
                ),
                verticalSpace(6),
              ],

              // Drive System
              if (!_hideIfEmpty(cubit.driveSystemValue)) ...[
                CustomDropdown(
                  selectedValue: cubit.driveSystemValue,
                  label: S.of(context).driveSystem,
                  options: PostFormConstants.driveSystemList,
                  onChanged: (value) => cubit.updateDriveSystemValue(value),
                ),
                verticalSpace(6),
              ],

              if ((cubit.fuelValue ?? '').toLowerCase() != 'electric') ...[
                if (!_hideIfEmpty(cubit.cylinderValue)) ...[
                  CustomDropdown(
                    selectedValue: cubit.cylinderValue,
                    label: S.of(context).cylinder,
                    options: PostFormConstants.cylinderList,
                    onChanged: (value) => cubit.updateCylinderValue(value),
                  ),
                  verticalSpace(6),
                ],
              ],

              // Kms/Mile + Mileage block — hidden entirely when mileageLabel == false (e.g. rent)
              if (widget.config['mileageLabel'] != false) ...[
                if (!_hideIfEmpty(cubit.kilometresValue)) ...[
                  CustomDropdown(
                    selectedValue: cubit.kilometresValue,
                    label: S.of(context).kilometresMiles,
                    options: PostFormConstants.kilometresList,
                    onChanged: (value) => cubit.updateKilometresValue(value),
                  ),
                  verticalSpace(6),
                ],

                // Mileage: slider + حقل إدخال يدوي (رقم واحد فعلي، مش نطاق)
                if (widget.config['showMileageValue'] == true ||
                    cubit.carConditionValue == 'Used' ||
                    cubit.carConditionValue == 'Damage')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            S.of(context).mileage,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: ColorsManager.primaryText(context),
                            ),
                          ),
                          const Spacer(),
                          // ✅ حقل صغير — فاصلة الآلاف بتتحط لايف أثناء الكتابة
                          SizedBox(
                            width: 100.w,
                            height: 32.h,
                            child: TextField(
                              controller: _mileageDisplayController,
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                _ThousandsInputFormatter(),
                              ],
                              style: TextStyle(fontSize: 12.sp),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 6.h,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                suffixText: cubit.kilometresValue ?? 'Kms',
                                suffixStyle: TextStyle(fontSize: 9.sp),
                              ),
                              onChanged: (value) {
                                // القيمة المكتوبة (فيها فواصل) — نشيلها قبل التخزين
                                final digitsOnly = value.replaceAll(',', '');
                                final parsed = double.tryParse(digitsOnly) ?? 0;
                                final clamped = parsed.clamp(0, 500000);
                                setState(() {
                                  cubit.kmOrMileController?.text = clamped
                                      .toInt()
                                      .toString();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      MileageSlider(
                        label: '', // العنوان ظاهر فوق جنب الحقل بالفعل
                        unit: cubit.kilometresValue ?? 'Kms',
                        value:
                            double.tryParse(
                              cubit.kmOrMileController?.text ?? '0',
                            ) ??
                            0,
                        onChanged: (val) {
                          cubit.kmOrMileController?.text = val
                              .toInt()
                              .toString();
                          setState(() {});
                        },
                      ),
                    ],
                  )
                else if (!_hideIfEmpty(cubit.kilometresValue)) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).mileage,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorsManager.primaryText(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFEDEDED)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${S.of(context).zero} ${PostFormOptionLabels.translate(context, cubit.kilometresValue ?? 'Kms')}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
