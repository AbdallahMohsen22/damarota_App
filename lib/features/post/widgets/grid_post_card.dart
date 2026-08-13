// ignore_for_file: must_be_immutable
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../../../core/networking/api_constants.dart';
import '../../../core/theming/colors.dart';
import '../model/post_model.dart';
import 'currency_icon.dart';

/// ✅ كارد عرض البوست داخل الشبكة (Grid) - بنفس تصميم التطبيق:
/// صورة الموديل وفوقها (الميك | الموديل | السنة) كأوفرلاي، وتحت الصورة
/// السعر بالدرهم فقط (بدون أي تفاصيل أخرى).
class GridPostCard extends StatelessWidget {
  const GridPostCard({required this.postModel, required this.onTap, super.key});

  final Post postModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final post = postModel.post;
    if (post == null) return const SizedBox.shrink();

    final num? priceNumber =
        post.usedAndNew?.sellingPriceNumber ?? post.damage?.typingNumder;

    final String priceText = (priceNumber == null || priceNumber == 0)
        ? S.of(context).askUs
        : NumberFormat.decimalPattern('en_US').format(priceNumber.round());

    // تجميع قيم المواصفات (Specs) المتاحة لتمريرها في عنوان الكارد
    final String specsValue = [
      post.fuel,
      post.transmission,
      post.driveSystem,
    ].where((s) => s != null && s.isNotEmpty).join(' | ').trim();

    // صياغة الـ titleText بناءً على تعديلك المطلوب
    final String titleText =
        '${post.carMake ?? ''} ${post.carModel ?? ''} ${post.carTrim ?? ''} ${post.modelYear?.toInt() ?? ''}${specsValue.isNotEmpty ? ' $specsValue' : ''}'
            .trim();

    final imageUrl = post.images != null && post.images!.isNotEmpty
        ? "${ApiConstants.imageApi}${post.images!.first}"
        : '';

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: Colors.grey.shade300),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey,
                      child: const Center(
                        child: Icon(Icons.broken_image, color: Colors.white),
                      ),
                    ),
                  ),
                  // ✅ نص الميك/موديل/سنة والمواصفات فوق الصورة
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.55),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        titleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 4.h),
          // ✅ السعر بالدرهم فقط تحت الصورة
          // Text(
          //   '${S.of(context).aed} $priceText',
          //   textAlign: TextAlign.center,
          //   maxLines: 1,
          //   overflow: TextOverflow.ellipsis,
          //   style: TextStyle(
          //     fontSize: 12.sp,
          //     fontWeight: FontWeight.w700,
          //     foreground: ColorsManager.deepGoldPaint(context),
          //   ),
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CurrencyIcon(
                type: 'aed',
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
              ),
              const SizedBox(width: 4),
              Text(
                priceText,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  foreground: ColorsManager.deepGoldPaint(context),
                ),
              ),
            ],
          ),

          SizedBox(height: 6.h),
        ],
      ),
    );
  }
}
