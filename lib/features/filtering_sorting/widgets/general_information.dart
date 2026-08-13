import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../cubit/sorrting_cubit.dart';
import '../sort_filter_variable.dart';



class GeneralInfoFilter extends StatefulWidget {
  const GeneralInfoFilter({super.key});

  @override
  State<GeneralInfoFilter> createState() => _GeneralInfoFilterState();
}

class _GeneralInfoFilterState extends State<GeneralInfoFilter> {


  @override
  void initState() {
    super.initState();


  }


    @override
  Widget build(BuildContext context) {
    SortingCubits sortCubit = SortingCubits.get(context);

    return  Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Padding(padding:EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h,
        ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  showMultiSelectBottomSheet(
                    context: context,
                    label: 'Subscriber Type',
                    options: subscriberList,
                    selectedValues:
                    sortSubscriberType ?? [],
                    onChanged: (List<String> selected) {
                      setState(() {
                        sortSubscriberType = selected;
                        // cubit.sortFilterAllField();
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
                    borderRadius:
                    BorderRadius.circular(7),
                    border: Border.all(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Subscriber Type',
                        style: TextStyles
                            .font14LightGrayRegular(context),
                      ),
                      const Spacer(),
                      Text(
                        sortSubscriberType!.isEmpty
                            ? 'Select Options'
                            : '${sortSubscriberType!.contains('All') ? subscriberList.length - 1 : sortSubscriberType!.length} Selected',
                        style:
                        TextStyles.font14GrayRegular(context),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              verticalSpace(6),

              InkWell(
                onTap: () {
                  showMultiSelectBottomSheet(
                    context: context,
                    label: 'City motor',
                    options: cityList,
                    selectedValues:
                    sortSubscriberCity ?? [],
                    onChanged: (List<String> selected) {
                      setState(() {
                        sortSubscriberCity = selected;
                        // cubit.sortFilterAllField();
                      });
                      sortCubit.sortFilterAllField();                    },
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: ColorsManager.moreLightGray(context),
                    borderRadius:
                    BorderRadius.circular(7),
                    border: Border.all(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'City motor',
                        style: TextStyles
                            .font14LightGrayRegular(context),
                      ),
                      const Spacer(),
                      Text(
                        sortSubscriberCity!.isEmpty
                            ? 'Select Options'
                            : '${sortSubscriberCity!.contains('All') ? cityList.length - 1 : sortSubscriberCity!.length} Selected',
                        style:
                        TextStyles.font14GrayRegular(context),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),


    );
  }
}
