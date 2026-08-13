import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/colors.dart';

class ReusableBorderedImageCopy extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool? withoutborder;
  final bool? iccard;

  const ReusableBorderedImageCopy({
    Key? key,
    required this.imageUrl,
    this.size = 35.0,
    this.withoutborder = false,
    this.iccard = false,
  }) : super(key: key);

  static const double fixedRadius = 5.0;

  bool get _isAsset => !imageUrl.toLowerCase().startsWith('http');

  @override
  Widget build(BuildContext context) {
    return Container(
      height: iccard! ? 20 : 30,
      width: size,
      decoration: BoxDecoration(
        border: withoutborder! ? null : null,
        borderRadius: BorderRadius.circular(fixedRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(fixedRadius),
        child: _isAsset
            ? Image.asset(
                imageUrl,
                height: size,
                width: size,
              )
            : CachedNetworkImage(
                height: 30,
                width: size,
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Center(
                  child: Text(
                    'Loading...',
                    style: TextStyle(
                      // color: ColorsManager.deepGold(context),
                      foreground: ColorsManager.deepGoldPaint(context),

                      fontSize: 12.0.sp,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
      ),
    );
  }
}
