// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/features/post/model/post_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// class PostDetailsGrid extends StatelessWidget {
//   const PostDetailsGrid({
//     required this.postModel,
//     this.showOnlyTiles = false,
//     super.key,
//   });

//   final Post postModel;
//   final bool showOnlyTiles;

//   @override
//   Widget build(BuildContext context) {
//     final post = postModel.post;
//     if (post == null) return const SizedBox.shrink();

//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final isRental = post.businessGate == 'Rental' || post.isRent == true;
//     final gate = (post.businessGate ?? '').toLowerCase();
//     final condition = (post.conditionMotor ?? '').toLowerCase();
//     final isDamagePost = condition == 'damage';
//     final isAuctionDamage = gate == 'auction' && isDamagePost;
//     final isSellDamage =
//         (gate == 'sell' || gate == 'trade' || gate == 'motor') && isDamagePost;
//     final showPrimarySecondary =
//         isDamagePost && (isAuctionDamage || isSellDamage);

//     final colorValue = [post.intColor, post.extColor]
//         .where((c) => c != null && c.isNotEmpty)
//         .join(', ');

//     final cells = <_SpecCell>[
//       if (!isRental && (post.conditionMotor?.isNotEmpty ?? false))
//         _SpecCell('Condition', post.conditionMotor!),
//       if (post.carmakeOrigin?.isNotEmpty ?? false)
//         _SpecCell('Make Origin', post.carmakeOrigin!),
//       if (post.regionalSpecs?.isNotEmpty ?? false)
//         _SpecCell('Specs', post.regionalSpecs!),
//       if (post.bodyCategory?.isNotEmpty ?? false)
//         _SpecCell('Body Type', post.bodyCategory!),
//       if (post.motorWord?.isNotEmpty ?? false)
//         _SpecCell('Motor', post.motorWord!),
//       if (post.specsTrim?.isNotEmpty ?? false)
//         _SpecCell('Specs Trim', post.specsTrim!),
//       if (colorValue.isNotEmpty) _SpecCell('Color', colorValue),
//       if (!isRental && (post.steeringSide?.isNotEmpty ?? false))
//         _SpecCell('Steering', post.steeringSide!),
//       if (post.sunRoof?.isNotEmpty ?? false)
//         _SpecCell('Sun Roof', post.sunRoof!),
//       if (!isRental && (post.seats?.isNotEmpty ?? false))
//         _SpecCell('Seats', post.seats!),
//       if (post.doors?.isNotEmpty ?? false) _SpecCell('Doors', post.doors!),
//       if (post.conversionBody?.isNotEmpty ?? false)
//         _SpecCell('Body', post.conversionBody!),
//       if (isRental && (post.rentType?.isNotEmpty ?? false))
//         _SpecCell('Available', post.rentType!.first),
//     ];

//     final usedAndNew = post.usedAndNew;
//     final warranty = usedAndNew?.warranty ?? '';
//     final sellingUAEOnly = usedAndNew?.sellingUAEOnly ?? '';
//     final damage = post.damage;
//     final primaryLabel =
//         damage?.primaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';
//     final secondaryLabel =
//         damage?.secondaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';

//     final hasWarrantyOrSelling =
//         warranty.isNotEmpty || sellingUAEOnly.isNotEmpty;

//     if (!showOnlyTiles) {
//       if (warranty.isNotEmpty) cells.add(_SpecCell('Warranty', warranty));
//       if (sellingUAEOnly.isNotEmpty)
//         cells.add(_SpecCell('Selling', sellingUAEOnly));
//       if (showPrimarySecondary) {
//         cells.add(
//             _SpecCell('Primary', primaryLabel.isNotEmpty ? primaryLabel : '—'));
//         cells.add(_SpecCell(
//             'Secondary', secondaryLabel.isNotEmpty ? secondaryLabel : '—'));
//       }
//     }

//     if (showOnlyTiles && !hasWarrantyOrSelling) {
//       return const SizedBox.shrink();
//     }
//     if (!showOnlyTiles && cells.isEmpty) {
//       return const SizedBox.shrink();
//     }

//     const int cellsPerPage = 8;
//     final List<List<_SpecCell>> pages = [];
//     if (!showOnlyTiles && cells.isNotEmpty) {
//       for (int i = 0; i < cells.length; i += cellsPerPage) {
//         pages.add(cells.sublist(i,
//             i + cellsPerPage > cells.length ? cells.length : i + cellsPerPage));
//       }
//     }

//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (pages.isNotEmpty) ...[
//             _SwipeableSpecGrid(pages: pages),
//             SizedBox(height: 8.h),
//           ],
//           if (showOnlyTiles && hasWarrantyOrSelling) ...[
//             SizedBox(height: 2.h),
//             Center(
//               child: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
//                 decoration: BoxDecoration(
//                   color: isDark
//                       ? Colors.black.withOpacity(0.45)
//                       : Colors.white.withOpacity(0.85),
//                   borderRadius: BorderRadius.circular(10.r),
//                   border: Border.all(
//                     color: isDark
//                         ? Colors.white.withOpacity(0.12)
//                         : Colors.black.withOpacity(0.07),
//                   ),
//                 ),
//                 child: Wrap(
//                   alignment: WrapAlignment.center,
//                   spacing: 10.w,
//                   runSpacing: 5.h,
//                   children: [
//                     if (warranty.isNotEmpty) _WarrantyTile(value: warranty),
//                     if (sellingUAEOnly.isNotEmpty)
//                       _WarrantyTile(value: sellingUAEOnly),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────── swipeable spec grid ───────────────────
// class _SwipeableSpecGrid extends StatefulWidget {
//   const _SwipeableSpecGrid({required this.pages});
//   final List<List<_SpecCell>> pages;

//   @override
//   State<_SwipeableSpecGrid> createState() => _SwipeableSpecGridState();
// }

// class _SwipeableSpecGridState extends State<_SwipeableSpecGrid> {
//   int _currentPage = 0;

//   @override
//   Widget build(BuildContext context) {
//     final pageCount = widget.pages.length;
//     final cardHeight = 48.h;
//     final totalHeight = cardHeight * 2 + 8.h;

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         SizedBox(
//           height: totalHeight,
//           child: PageView.builder(
//             itemCount: pageCount,
//             onPageChanged: (index) => setState(() => _currentPage = index),
//             itemBuilder: (context, pageIndex) {
//               final pageCells = widget.pages[pageIndex];
//               return Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 2.w),
//                 child: Wrap(
//                   spacing: 6.w,
//                   runSpacing: 6.h,
//                   children: pageCells
//                       .map((c) => _GridCard(title: c.label, value: c.value))
//                       .toList(),
//                 ),
//               );
//             },
//           ),
//         ),
//         if (pageCount > 1) ...[
//           SizedBox(height: 6.h),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(pageCount, (i) {
//               return Container(
//                 width: i == _currentPage ? 8.w : 5.w,
//                 height: 5.h,
//                 margin: EdgeInsets.symmetric(horizontal: 2.w),
//                 decoration: BoxDecoration(
//                   color: i == _currentPage
//                       ? const Color(0xffa57e62)
//                       : Colors.grey.shade400,
//                   borderRadius: BorderRadius.circular(3.r),
//                 ),
//               );
//             }),
//           ),
//         ],
//       ],
//     );
//   }
// }

// // ─────────────────── helper data class ───────────────────
// class _SpecCell {
//   final String label;
//   final String value;
//   const _SpecCell(this.label, this.value);
// }

// // ─────────────────── spec grid card ───────────────────
// class _GridCard extends StatelessWidget {
//   const _GridCard({required this.title, required this.value});
//   final String title;
//   final String value;

//   @override
//   Widget build(BuildContext context) {
//     final cardWidth = (MediaQuery.sizeOf(context).width - 48.w) / 4;
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return ClipRRect(
//       borderRadius: BorderRadius.circular(10.r),
//       child: Container(
//         width: cardWidth,
//         padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
//         decoration: BoxDecoration(
//           // شفاف بس واضح فوق الصور
//           color: isDark
//               ? Colors.black.withOpacity(0.55)
//               : Colors.white.withOpacity(0.72),
//           borderRadius: BorderRadius.circular(10.r),
//           border: Border.all(
//             color: isDark
//                 ? Colors.white.withOpacity(0.15)
//                 : Colors.black.withOpacity(0.08),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(isDark ? 0.35 : 0.10),
//               blurRadius: 4,
//               offset: const Offset(0, 1),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               title.toUpperCase(),
//               style: TextStyle(
//                 fontSize: 7.sp,
//                 fontWeight: FontWeight.w500,
//                 letterSpacing: 0.4,
//                 height: 1.2,
//                 // label: رمادي في اللايت، رمادي فاتح في الدارك
//                 color: isDark ? Colors.grey[400] : Colors.grey[600],
//               ),
//               textAlign: TextAlign.center,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             SizedBox(height: 3.h),
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: 10.sp,
//                 fontWeight: FontWeight.w700,
//                 height: 1.2,
//                 // value: أبيض في الدارك، أسود في اللايت — دايماً واضح
//                 color: isDark ? Colors.white : Colors.black87,
//               ),
//               textAlign: TextAlign.center,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────── warranty checkbox tile ───────────────────
// class _WarrantyTile extends StatelessWidget {
//   const _WarrantyTile({required this.value});
//   final String value;

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 14.w,
//           height: 14.h,
//           decoration: BoxDecoration(
//             border: Border.all(
//               color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
//               width: 1.5,
//             ),
//             borderRadius: BorderRadius.circular(3.r),
//             color: isDark
//                 ? Colors.black.withOpacity(0.4)
//                 : Colors.white.withOpacity(0.6),
//           ),
//           child: Center(
//             child: Container(
//               width: 7.w,
//               height: 7.h,
//               decoration: BoxDecoration(
//                 color: const Color(0xffa57e62),
//                 borderRadius: BorderRadius.circular(2.r),
//               ),
//             ),
//           ),
//         ),
//         SizedBox(width: 4.w),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 9.sp,
//             fontWeight: FontWeight.w500,
//             color: isDark ? Colors.white : Colors.black87,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostDetailsGrid extends StatelessWidget {
  const PostDetailsGrid({
    required this.postModel,
    this.showOnlyTiles = false,
    super.key,
  });

  final Post postModel;
  final bool showOnlyTiles;

  @override
  Widget build(BuildContext context) {
    final post = postModel.post;
    if (post == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRental = post.businessGate == 'Rental' || post.isRent == true;
    final gate = (post.businessGate ?? '').toLowerCase();
    final condition = (post.conditionMotor ?? '').toLowerCase();
    final isDamagePost = condition == 'damage';
    final isAuctionDamage = gate == 'auction' && isDamagePost;
    final isSellDamage =
        (gate == 'sell' || gate == 'trade' || gate == 'motor') && isDamagePost;
    final showPrimarySecondary =
        isDamagePost && (isAuctionDamage || isSellDamage);

    final colorValue = [
      post.intColor,
      post.extColor,
    ].where((c) => c != null && c.isNotEmpty).join(', ');

    final cells = <_SpecCell>[
      if (!isRental && (post.conditionMotor?.isNotEmpty ?? false))
        _SpecCell('Condition', post.conditionMotor!),
      if (post.carmakeOrigin?.isNotEmpty ?? false)
        _SpecCell('Make Origin', post.carmakeOrigin!),
      // ✅ تم نقل "Specs" (regionalSpecs) لتظهر جنب السنة مباشرة في CarDetails
      // ولم تعد تظهر هنا في الـ grid
      // if (post.regionalSpecs?.isNotEmpty ?? false)
      //   _SpecCell('Specs', post.regionalSpecs!),
      if (post.bodyCategory?.isNotEmpty ?? false)
        _SpecCell('Body Type', post.bodyCategory!),
      if (post.motorWord?.isNotEmpty ?? false)
        _SpecCell('Motor', post.motorWord!),
      if (post.specsTrim?.isNotEmpty ?? false)
        _SpecCell('Specs Trim', post.specsTrim!),
      if (colorValue.isNotEmpty) _SpecCell('Color', colorValue),
      if (!isRental && (post.steeringSide?.isNotEmpty ?? false))
        _SpecCell('Steering', post.steeringSide!),
      if (post.sunRoof?.isNotEmpty ?? false)
        _SpecCell('Sun Roof', post.sunRoof!),
      if (!isRental && (post.seats?.isNotEmpty ?? false))
        _SpecCell('Seats', post.seats!),
      if (post.doors?.isNotEmpty ?? false) _SpecCell('Doors', post.doors!),
      if (post.conversionBody?.isNotEmpty ?? false)
        _SpecCell('Body', post.conversionBody!),
      if (isRental && (post.rentType?.isNotEmpty ?? false))
        _SpecCell('Available', post.rentType!.first),
    ];

    final usedAndNew = post.usedAndNew;
    final warranty = usedAndNew?.warranty ?? '';
    final sellingUAEOnly = usedAndNew?.sellingUAEOnly ?? '';
    final damage = post.damage;
    final primaryLabel =
        damage?.primaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';
    final secondaryLabel =
        damage?.secondaryDamage?.where((s) => s.isNotEmpty).join(', ') ?? '';

    final hasWarrantyOrSelling =
        warranty.isNotEmpty || sellingUAEOnly.isNotEmpty;

    if (!showOnlyTiles) {
      if (warranty.isNotEmpty) cells.add(_SpecCell('Warranty', warranty));
      // if (sellingUAEOnly.isNotEmpty)
      //   cells.add(_SpecCell('Selling', sellingUAEOnly));
      if (showPrimarySecondary) {
        cells.add(
          _SpecCell('Primary', primaryLabel.isNotEmpty ? primaryLabel : '—'),
        );
        cells.add(
          _SpecCell(
            'Secondary',
            secondaryLabel.isNotEmpty ? secondaryLabel : '—',
          ),
        );
      }
    }

    if (showOnlyTiles && !hasWarrantyOrSelling) {
      return const SizedBox.shrink();
    }
    if (!showOnlyTiles && cells.isEmpty) {
      return const SizedBox.shrink();
    }

    const int cellsPerPage = 8;
    final List<List<_SpecCell>> pages = [];
    if (!showOnlyTiles && cells.isNotEmpty) {
      for (int i = 0; i < cells.length; i += cellsPerPage) {
        pages.add(
          cells.sublist(
            i,
            i + cellsPerPage > cells.length ? cells.length : i + cellsPerPage,
          ),
        );
      }
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pages.isNotEmpty) ...[
            _SwipeableSpecGrid(pages: pages),
            SizedBox(height: 8.h),
          ],
          if (showOnlyTiles && hasWarrantyOrSelling) ...[
            SizedBox(height: 2.h),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.black.withOpacity(0.45)
                      : Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.12)
                        : Colors.black.withOpacity(0.07),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10.w,
                  runSpacing: 5.h,
                  children: [
                    if (warranty.isNotEmpty) _WarrantyTile(value: warranty),
                    if (sellingUAEOnly.isNotEmpty)
                      _WarrantyTile(value: sellingUAEOnly),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────── swipeable spec grid ───────────────────
class _SwipeableSpecGrid extends StatefulWidget {
  const _SwipeableSpecGrid({required this.pages});
  final List<List<_SpecCell>> pages;

  @override
  State<_SwipeableSpecGrid> createState() => _SwipeableSpecGridState();
}

class _SwipeableSpecGridState extends State<_SwipeableSpecGrid> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final pageCount = widget.pages.length;
    final cardHeight = 48.h;
    final totalHeight = cardHeight * 2 + 8.h;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: totalHeight,
          child: PageView.builder(
            itemCount: pageCount,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, pageIndex) {
              final pageCells = widget.pages[pageIndex];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: pageCells
                      .map((c) => _GridCard(title: c.label, value: c.value))
                      .toList(),
                ),
              );
            },
          ),
        ),
        if (pageCount > 1) ...[
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(pageCount, (i) {
              return Container(
                width: i == _currentPage ? 8.w : 5.w,
                height: 5.h,
                margin: EdgeInsets.symmetric(horizontal: 2.w),
                decoration: BoxDecoration(
                  color: i == _currentPage
                      ? const Color(0xffa57e62)
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

// ─────────────────── helper data class ───────────────────
class _SpecCell {
  final String label;
  final String value;
  const _SpecCell(this.label, this.value);
}

// ─────────────────── spec grid card ───────────────────
class _GridCard extends StatelessWidget {
  const _GridCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cardWidth = (MediaQuery.sizeOf(context).width - 48.w) / 4;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        width: cardWidth,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withOpacity(0.55)
              : Colors.white.withOpacity(0.72),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.15)
                : Colors.black.withOpacity(0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.10),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 7.sp,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
                height: 1.2,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 3.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── warranty checkbox tile ───────────────────
class _WarrantyTile extends StatelessWidget {
  const _WarrantyTile({required this.value});
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14.w,
          height: 14.h,
          decoration: BoxDecoration(
            border: Border.all(
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(3.r),
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.white.withOpacity(0.6),
          ),
          child: Center(
            child: Container(
              width: 7.w,
              height: 7.h,
              decoration: BoxDecoration(
                color: const Color(0xffa57e62),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          value,
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}
