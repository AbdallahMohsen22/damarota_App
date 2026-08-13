import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theming/styles.dart';

class InteractionButton extends StatelessWidget {
  final String iconAsset;
  final VoidCallback? onTap;
  final String? label;
  final Color? iconColor;
  final double size;
  final bool? isstory;

  const InteractionButton({
    Key? key,
    required this.iconAsset,
    this.onTap,
    this.label,
    this.iconColor,
    this.size = 22,
    this.isstory = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ثابت لحجم الأيقونة حتى مع اختلاف التصميم الداخلي للـ SVG
          SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SvgPicture.asset(
                'assets/images/svg_icons/interaction/$iconAsset',
                width: size,
                height: size,
                colorFilter: iconColor != null
                    ? ColorFilter.mode(iconColor!, BlendMode.srcIn)
                    : null,
              ),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 4),
           !isstory!?
            Text(
              label!,
              style: TextStyles.osecondary9Text(context),
              textAlign: TextAlign.center,
            )
               :Text(
             label!,
             style: TextStyle(
                 fontFamily: 'TradeGothic',
                 fontSize: 12.sp,
                 fontWeight: FontWeight.bold,
                 color: Colors.white
             ),
             textAlign: TextAlign.center,
           ),


          ],
        ],
      ),
    );
  }
}

