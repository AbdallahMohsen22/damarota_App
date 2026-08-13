import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/widgets/drop_down_button_list.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_subsc_cuibt.dart';

class DropDownChangeForSubscriberFormFields extends StatefulWidget {
  const DropDownChangeForSubscriberFormFields({super.key});

  @override
  State<DropDownChangeForSubscriberFormFields> createState() =>
      _DropDownChangeForSubscriberFormFieldsState();
}

class _DropDownChangeForSubscriberFormFieldsState
    extends State<DropDownChangeForSubscriberFormFields> {
  @override
  void initState() {
    super.initState();
    // تأكد أن القوائم تم تحميلها
    final cubit = RegisterSubsCubits.get(context);
    if (cubit.businessCityNamesList.isEmpty) {
      cubit.fetchBusinessCities(); // تأكد من استدعاء البيانات
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterSubsCubits, RegisterStates>(
      builder: (context, state) {
        final cubit = RegisterSubsCubits.get(context);
        // تحقق من البيانات قبل العرض
        if (cubit.subscriberList.isEmpty ||
            cubit.businessCityNamesList.isEmpty ||
            cubit.businessZoneList.isEmpty) {
          // إذا كانت القوائم فارغة، عرض مؤشر تحميل
          return Center(
            child: CircularProgressIndicator(
              // ✅ FIX: Theme-aware progress indicator color
              color: Theme.of(context).colorScheme.primary,
            ),
          );
        }
        return Column(
          children: [
            /// Subscriber type
            DropDownButtonList(
              list: cubit.subscriberList,
              listValue: cubit.subscriberValue ?? cubit.subscriberList.first,
              lableText: 'Subscriber type',
              lableStyle: TextStyles.font14DarkBlueMedium(context),
            ),
            const SizedBox(height: 10.0),

            /// Business City Dropdown
            DropdownButtonFormField<String>(
              value: cubit.businessCityValue,
              items: cubit.businessCityNamesList
                  .map((city) => DropdownMenuItem<String>(
                        value: city,
                        child: Text(
                          city,
                          // ✅ FIX: Apply theme-aware text style
                          style: TextStyles.font14DarkBlueMedium(context),
                        ),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  cubit.onBusinessCitySelected(value);
                }
              },
              style: TextStyles.font14DarkBlueMedium(context),
              decoration: _decoration("Business City", context),
            ),
            const SizedBox(height: 10.0),

            /// Business Zone Dropdown
            DropdownButtonFormField<String>(
              value: cubit.businessZoneValue,
              items: cubit.businessZoneList
                  .map((zone) => DropdownMenuItem<String>(
                        value: zone,
                        child: Text(
                          zone,
                          // ✅ FIX: Apply theme-aware text style
                          style: TextStyles.font14DarkBlueMedium(context),
                        ),
                      ))
                  .toList(),
              onChanged: cubit.businessCityValue == null
                  ? null
                  : (value) {
                      if (value != null) {
                        cubit.businessZoneValue = value;
                        cubit.emit(RegisterStateUpdate());
                      }
                    },
              style: TextStyles.font14DarkBlueMedium(context),
              decoration: _decoration("Business Zone", context),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _decoration(String label, BuildContext context) {
    return InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      focusedBorder: OutlineInputBorder(
        borderSide:
            BorderSide(color: ColorsManager.mainBlue(context), width: 1.3),
        borderRadius: BorderRadius.circular(16.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide:
            BorderSide(color: ColorsManager.lighterGray(context), width: 1.3),
        borderRadius: BorderRadius.circular(16.0),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error, width: 1.3), // ✅ FIX
        borderRadius: BorderRadius.circular(16.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error, width: 1.3), // ✅ FIX
        borderRadius: BorderRadius.circular(16.0),
      ),
      labelStyle: TextStyles.font14LightGrayRegular(context),
      labelText: label,
      fillColor: ColorsManager.moreLightGray(context),
      filled: true,
    );
  }
}
