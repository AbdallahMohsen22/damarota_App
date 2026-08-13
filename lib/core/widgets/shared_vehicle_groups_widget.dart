import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/car_body_type_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/theming/styles.dart';

import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/categorycar_cubit.dart';

const kMotorGradient = [
  Color(0xFFD2B095),
  Color(0xFFB49076),
  Color(0xFFA67F62),
];

class VehicleItem {
  final String image;
  final String title;
  final VoidCallback onTap;
  const VehicleItem({
    required this.image,
    required this.title,
    required this.onTap,
  });
}

class VehicleGroup {
  final String title;
  final String statKey;
  final List<VehicleItem> items;
  final bool isTwoRow; // only Light & Medium
  final bool isComingSoon; // last 3 groups
  const VehicleGroup({
    required this.title,
    required this.statKey,
    required this.items,
    this.isTwoRow = false,
    this.isComingSoon = false,
  });
}

/// Renders all vehicle groups: header + row(s) per group.
/// Each group gets a fixed height (not Expanded) so images always render
/// with a guaranteed, non-zero constraint regardless of parent layout.
class VehicleGroupsList extends StatelessWidget {
  final List<VehicleGroup> groups;
  final double singleRowHeight;
  final double twoRowHeight;

  const VehicleGroupsList({
    super.key,
    required this.groups,
    this.singleRowHeight = 78,
    this.twoRowHeight = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: groups
          .map((g) => _GroupSection(
                group: g,
                rowHeight: g.isTwoRow ? twoRowHeight : singleRowHeight,
              ))
          .toList(),
    );
  }
}

class _GroupSection extends StatelessWidget {
  final VehicleGroup group;
  final double rowHeight;
  const _GroupSection({required this.group, required this.rowHeight});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: group.title, statKey: group.statKey),
          SizedBox(
            height: rowHeight.h,
            child: group.isTwoRow
                ? _TwoRowGrid(items: group.items)
                : _SingleRow(
                    items: group.items, isComingSoon: group.isComingSoon),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String statKey;
  const _SectionHeader({required this.title, required this.statKey});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 2.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 14.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: kMotorGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 6.w),
          Text(title, style: TextStyles.font12BlackBold(context)),
          const Spacer(),
          BlocBuilder<CategoryCarAddCubit, CategoryCarState>(
            buildWhen: (_, cur) => cur is CategoryCarStatsSuccess,
            builder: (context, state) {
              if (state is CategoryCarStatsSuccess) {
                final count = state.statistics[statKey] ?? 0;
                return Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 7.w, vertical: 1.5.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: kMotorGradient),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    "$count",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }
}

class _SingleRow extends StatelessWidget {
  final List<VehicleItem> items;
  final bool isComingSoon;
  const _SingleRow({required this.items, this.isComingSoon = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: _ItemCard(
                  item: item,
                  isComingSoon: isComingSoon,
                  imageHeight: 36,
                  imageWidth: 50,
                  fontSize: 8.5,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _TwoRowGrid extends StatelessWidget {
  final List<VehicleItem> items;
  const _TwoRowGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final mid = (items.length / 2).ceil();
    final row1 = items.sublist(0, mid);
    final row2 = items.sublist(mid);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: row1
                  .map((item) => Expanded(
                        child: _ItemCard(
                          item: item,
                          imageHeight: 58,
                          imageWidth: 80,
                          fontSize: 9.5,
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: Row(
              children: row2
                  .map((item) => Expanded(
                        child: _ItemCard(
                          item: item,
                          imageHeight: 58,
                          imageWidth: 80,
                          fontSize: 9.5,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final VehicleItem item;
  final bool isComingSoon;
  final double imageHeight;
  final double imageWidth;
  final double fontSize;

  const _ItemCard({
    required this.item,
    required this.imageHeight,
    required this.imageWidth,
    required this.fontSize,
    this.isComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isComingSoon
          ? () {
              Constants.showToast(
                msg: "This category will be available soon",
                color: ColorsManager.softGold(context),
              );
            }
          : item.onTap,
      child: Container(
        margin: EdgeInsets.all(3.r),
        decoration: BoxDecoration(
          // Full light-gray background for coming-soon groups —
          // matches the old design's highlighted "soon" look.
          color: isComingSoon
              ? ColorsManager.lightGray(context)
              : (isDark ? const Color(0xFF2A2A2A) : Colors.white),
          borderRadius: BorderRadius.circular(8.r),
          border: isComingSoon
              ? null
              : Border.all(
                  color: const Color(0xFFD2B095).withOpacity(0.5),
                  width: 1,
                ),
          boxShadow: isComingSoon
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withOpacity(0.10),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ImageBodyTypeItem(
              imagePath: item.image,
              imageHeight: imageHeight,
              imageWidth: imageWidth,
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize.sp,
                  fontWeight: FontWeight.w600,
                  color: isComingSoon
                      ? Colors.grey.shade700
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
