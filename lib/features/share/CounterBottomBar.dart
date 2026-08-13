import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/theming/colors.dart';

import 'package:flutter_svg/flutter_svg.dart';

class CounterBottomBar extends StatelessWidget {
  final int currentIndex;
  final int listLength;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const CounterBottomBar({
    Key? key,
    required this.currentIndex,
    required this.listLength,
    required this.onPrevious,
    required this.onNext,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.h,
      width: 75.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ✅ العداد في المنتصف مع خلفية شفافة سوداء
          Positioned(
            bottom: 10.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 75.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: listLength == 0
                            ? '0'
                            : '${(currentIndex + 1).clamp(1, listLength)}',
                        style: TextStyle(
                          fontFamily: 'Digital7',
                          // color: ColorsManager.deepGold(context),
                          foreground: ColorsManager.deepGoldPaint(context),

                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const TextSpan(
                        text: ':',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: '$listLength',
                        style: TextStyle(
                          fontFamily: 'Digital7',
                          color: Colors.white,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ✅ السهم للأسفل (التالي)
          Positioned(
            bottom: 7.h,
            right: 50.w,
            child: GestureDetector(
              onTap: currentIndex < listLength - 1 ? onNext : null,
              child: SvgPicture.asset(
                'assets/images/svg_icons/Downs.svg',
                width: 26.w,
                height: 26.h,
                colorFilter: ColorFilter.mode(
                  currentIndex < listLength - 1
                      ? Colors.white
                      : ColorsManager.deepGold(context),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),

          // ✅ السهم للأعلى (السابق)
          Positioned(
            bottom: 7.h,
            left: 50.w,
            child: GestureDetector(
              onTap: currentIndex > 0 ? onPrevious : null,
              child: SvgPicture.asset(
                'assets/images/svg_icons/upp.svg',
                width: 26.w,
                height: 26.h,
                colorFilter: ColorFilter.mode(
                  currentIndex > 0
                      ? Colors.white
                      : ColorsManager.deepGold(context),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
