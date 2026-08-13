import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';

class ImageBodyTypeItem extends StatelessWidget {
  const ImageBodyTypeItem({
    super.key,
    required this.imagePath,
    this.imageHeight,
    this.imageWidth,
    this.color,
  });

  final String imagePath;
  final double? imageHeight;
  final double? imageWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        // boxShadow: color == null
        //     ? null
        //     : [
        //         BoxShadow(
        //           color: ColorsManager.deepGold(context).withValues(alpha: 0.6),
        //           spreadRadius: 2,
        //           blurRadius: 4,
        //           offset: const Offset(0, 0),
        //         ),
        //       ],
      ),
      child: Image.asset(
        imagePath,
        width: imageWidth ?? 90,
        height: imageHeight ?? 70,
        fit: BoxFit.cover,
        //color: color,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.image_not_supported,
            size: 20,
            color: color ?? ColorsManager.deepGold(context),
          );
        },
      ),
    );
  }
}
