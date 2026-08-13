import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../generated/l10n.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';

class CarConditionSection extends StatelessWidget {
  final String postType;
  final Map<String, dynamic> config;
  final ValueChanged<String>? onChanged;

  const CarConditionSection({
    super.key,
    required this.postType,
    required this.config,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Web: hidden when config.carCondition == false
    if (config['carCondition'] == false) {
      return const SizedBox.shrink();
    }

    final cubit = context.watch<BasePostFormCubit>();

    // Web: auctionDamage/auctionUsed use ['Used', 'Damage'] only
    final isAuction =
        postType == 'auctionDamage' || postType == 'auctionUsed';
    final options = isAuction
        ? PostFormConstants.carConditionListAuction
        : PostFormConstants.carConditionList;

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
              Text(S.of(context).carCondition,
                  style: TextStyles.font14BlackBold(context)),
              verticalSpace(12),

              CustomDropdown(
                selectedValue: cubit.carConditionValue,
                label: S.of(context).carCondition,
                options: options,
                onChanged: (value) {
                  cubit.updateCarCondition(value);
                  if (onChanged != null) {
                    onChanged!(value!);
                  }
                },
              ),
              verticalSpace(6),
            ],
          ),
        ),
      ),
    );
  }
}
