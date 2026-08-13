// // ignore_for_file: must_be_immutable
// import 'package:damarota_new/features/post/model/post_model.dart';
// import 'package:damarota_new/features/post/widgets/grid/grid_widget.dart';
// import 'package:damarota_new/features/post/widgets/grid/model/grid_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// class GridPostView extends StatelessWidget {
//   GridPostView({required this.postModel, super.key, this.isrent = false});
//   final Post postModel;
//   final bool? isrent;

//   @override
//   Widget build(BuildContext context) {
//     var mediaQuery = MediaQuery.of(context);
//     bool isPortrait = mediaQuery.orientation == Orientation.portrait;
//     var post = postModel.post!;
//     final gate = (post.businessGate ?? '').toLowerCase();
//     final condition = (post.conditionMotor ?? '').toLowerCase();
//     final isDamagePost = condition == 'damage';
//     final isAuctionDamage = gate == 'auction' && isDamagePost;
//     final isSellDamage =
//         (gate == 'sell' || gate == 'trade' || gate == 'motor') && isDamagePost;
//     final showPrimarySecondary =
//         isDamagePost && (isAuctionDamage || isSellDamage);
//     final damage = post.damage;
//     final primaryLabel =
//         damage?.primaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';
//     final secondaryLabel =
//         damage?.secondaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';

//     List<GridModel> carDetailes = [
//       if (!isrent!) ...[
//         GridModel(
//             title: 'Condition Motor', value: post.conditionMotor ?? 'No Data'),
//         GridModel(title: 'Make Origin', value: post.carmakeOrigin ?? 'No Data'),
//         GridModel(title: 'Specs', value: post.regionalSpecs ?? 'No Data'),
//       ],
//       GridModel(title: 'Body Type', value: post.bodyCategory ?? 'No Data'),
//       GridModel(title: 'Motor World', value: post.motorWord ?? 'No Data'),
//       GridModel(title: 'Specs Trim', value: post.specsTrim ?? 'No Data'),
//       GridModel(
//           title: 'Color',
//           value: post.intColor != null && post.extColor != null
//               ? "${post.intColor}, ${post.extColor}"
//               : 'No Data'),
//       if (!isrent!)
//         GridModel(
//             title: 'Steering Side', value: post.steeringSide ?? 'No Data'),
//       GridModel(title: 'Sun Roof', value: post.sunRoof ?? 'No Data'),
//       if (!isrent!) GridModel(title: 'Seats', value: post.seats ?? 'No Data'),
//       GridModel(title: 'Doors', value: post.doors ?? 'No Data'),
//       GridModel(
//           title: 'Body Conversation', value: post.conversionBody ?? 'No Data'),
//       if (isrent!)
//         GridModel(
//             title: 'Available',
//             value: post.rentType != null && post.rentType!.isNotEmpty
//                 ? post.rentType!.first
//                 : 'No Data'),
//       if (showPrimarySecondary) ...[
//         GridModel(
//             title: 'Primary',
//             value: primaryLabel.isNotEmpty ? primaryLabel : '—'),
//         GridModel(
//             title: 'Secondary',
//             value: secondaryLabel.isNotEmpty ? secondaryLabel : '—'),
//       ],
//     ];

//     bool isTablet = mediaQuery.size.shortestSide > 600;
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final availableHeight = constraints.maxHeight.isFinite
//             ? constraints.maxHeight
//             : (isPortrait
//                 ? (isTablet ? 400.h : 220.h)
//                 : (isTablet ? 700.h : 300.h));
//         return SizedBox(
//           height: availableHeight,
//           child: Center(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 10.w),
//               child: NotificationListener<ScrollNotification>(
//                 onNotification: (scrollNotification) => true,
//                 child: GridView.builder(
//                   padding: EdgeInsets.zero,
//                   shrinkWrap: true,
//                   physics: const BouncingScrollPhysics(),
//                   itemCount: carDetailes.length,
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: isPortrait
//                         ? (mediaQuery.size.shortestSide > 600 ? 4 : 4)
//                         : (mediaQuery.size.shortestSide > 600 ? 6 : 6),
//                     crossAxisSpacing: isPortrait ? 25.w : 10.w,
//                     mainAxisSpacing: isPortrait ? 2.h : 40.h,
//                     // mainAxisExtent: isPortrait
//                     //     ? (isTablet ? 50.h : 35.h)
//                     //     : (isTablet ? 150.h : 120.h),
//                     mainAxisExtent: isPortrait
//                         ? (isTablet ? 56.h : 40.h)
//                         : (isTablet ? 150.h : 120.h),
//                   ),
//                   itemBuilder: (context, index) =>
//                       GridWidget(gridModel: carDetailes[index]),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// ignore_for_file: must_be_immutable
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/grid/grid_widget.dart';
import 'package:damarota_new/features/post/widgets/grid/model/grid_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GridPostView extends StatelessWidget {
  GridPostView({required this.postModel, super.key, this.isrent = false});
  final Post postModel;
  final bool? isrent;

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = mediaQuery.orientation == Orientation.portrait;
    var post = postModel.post!;
    final gate = (post.businessGate ?? '').toLowerCase();
    final condition = (post.conditionMotor ?? '').toLowerCase();
    final isDamagePost = condition == 'damage';
    final isAuctionDamage = gate == 'auction' && isDamagePost;
    final isSellDamage =
        (gate == 'sell' || gate == 'trade' || gate == 'motor') && isDamagePost;
    final showPrimarySecondary =
        isDamagePost && (isAuctionDamage || isSellDamage);
    final damage = post.damage;
    final primaryLabel =
        damage?.primaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';
    final secondaryLabel =
        damage?.secondaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';

    List<GridModel> carDetailes = [
      if (!isrent!) ...[
        GridModel(
            title: 'Condition Motor', value: post.conditionMotor ?? 'No Data'),
        GridModel(title: 'Make Origin', value: post.carmakeOrigin ?? 'No Data'),
        // ✅ تم نقل Specs لتظهر جنب السنة في CarDetails، لم تعد تظهر هنا
        // GridModel(title: 'Specs', value: post.regionalSpecs ?? 'No Data'),
      ],
      GridModel(title: 'Body Type', value: post.bodyCategory ?? 'No Data'),
      GridModel(title: 'Motor World', value: post.motorWord ?? 'No Data'),
      GridModel(title: 'Specs Trim', value: post.specsTrim ?? 'No Data'),
      GridModel(
          title: 'Color',
          value: post.intColor != null && post.extColor != null
              ? "${post.intColor}, ${post.extColor}"
              : 'No Data'),
      if (!isrent!)
        GridModel(
            title: 'Steering Side', value: post.steeringSide ?? 'No Data'),
      GridModel(title: 'Sun Roof', value: post.sunRoof ?? 'No Data'),
      if (!isrent!) GridModel(title: 'Seats', value: post.seats ?? 'No Data'),
      GridModel(title: 'Doors', value: post.doors ?? 'No Data'),
      GridModel(
          title: 'Body Conversation', value: post.conversionBody ?? 'No Data'),
      if (isrent!)
        GridModel(
            title: 'Available',
            value: post.rentType != null && post.rentType!.isNotEmpty
                ? post.rentType!.first
                : 'No Data'),
      if (showPrimarySecondary) ...[
        GridModel(
            title: 'Primary',
            value: primaryLabel.isNotEmpty ? primaryLabel : '—'),
        GridModel(
            title: 'Secondary',
            value: secondaryLabel.isNotEmpty ? secondaryLabel : '—'),
      ],
    ];

    bool isTablet = mediaQuery.size.shortestSide > 600;
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : (isPortrait
                ? (isTablet ? 400.h : 220.h)
                : (isTablet ? 700.h : 300.h));
        return SizedBox(
          height: availableHeight,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollNotification) => true,
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: carDetailes.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isPortrait
                        ? (mediaQuery.size.shortestSide > 600 ? 4 : 4)
                        : (mediaQuery.size.shortestSide > 600 ? 6 : 6),
                    crossAxisSpacing: isPortrait ? 25.w : 10.w,
                    mainAxisSpacing: isPortrait ? 2.h : 40.h,
                    mainAxisExtent: isPortrait
                        ? (isTablet ? 56.h : 40.h)
                        : (isTablet ? 150.h : 120.h),
                  ),
                  itemBuilder: (context, index) =>
                      GridWidget(gridModel: carDetailes[index]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
