// ignore_for_file: must_be_immutable
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/networking/api_constants.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';

class CarDetails extends StatelessWidget {
  CarDetails({this.postModel, super.key});
  Post? postModel;

  @override
  Widget build(BuildContext context) {
    if (postModel == null || postModel!.post == null) {
      return const SizedBox.shrink();
    }
    var post = postModel!.post!;
    String millageMill;
    // if (post.millageMill == null) {
    //   millageMill = 'Zero';
    // } else {
    //   final roundedValue = post.millageMill!.round();
    //   millageMill = roundedValue == 0
    //       ? 'Zero'
    //       : NumberFormat.decimalPattern('en_US').format(roundedValue);
    // }
    if (post.millageMill == null) {
      millageMill = S.of(context).zero;
    } else {
      final roundedValue = post.millageMill!.round();
      millageMill = roundedValue == 0
          ? S.of(context).zero
          : NumberFormat.decimalPattern('en_US').format(roundedValue);
    }

    // String? Seatsnumer = post.seats;
    // var isrent = post.isRent;

    // // ✅ FIX: Theme-aware placeholder/error colors
    // final isDark = Theme.of(context).brightness == Brightness.dark;
    // final placeholderColor = isDark
    //     ? Colors.white.withValues(alpha: .7)
    //     : Colors.black.withValues(alpha: .7);
    // final iconColor = isDark ? Colors.grey.shade500 : Colors.grey.shade600;
    // // ✅ تغميق لون الفواصل "|" عشان توضح أكتر من الايقونات الفاتحة
    // final separatorColor = isDark ? Colors.grey.shade300 : Colors.grey.shade800;
    // // ✅ لون الـ "|" نفسها فقط: أسود في Light mode، أبيض بالكامل في Dark mode
    // final barColor = isDark ? Colors.white : Colors.black;

    // // ✅ خلفية الكونتينر: أبيض في Light mode فقط (كما طُلب)، وتُترك بدون
    // // تغيير (شفافة) في Dark mode.
    // final containerColor = isDark ? null : Colors.white;

    // // ✅ قيمة Specs (Regional Specs) هتتعرض جنب السنة مباشرة بدل ظهورها في الـ grid
    // // final String specsValue = post.regionalSpecs ?? '';

    // final String engineAspiratedValue = (post.engineAspirated == "Naturally")
    //     ? ''
    //     : (post.engineAspirated != null ? ' | ${post.engineAspirated}' : '');

    String? Seatsnumer = post.seats;
    var isrent = post.isRent;

    // ✅ FIX: Theme-aware placeholder/error colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark
        ? Colors.white.withValues(alpha: .7)
        : Colors.black.withValues(alpha: .7);
    final iconColor = isDark ? Colors.grey.shade500 : Colors.grey.shade600;
    final separatorColor = isDark ? Colors.grey.shade300 : Colors.grey.shade800;
    final barColor = isDark ? Colors.white : Colors.black;

    final containerColor = isDark ? null : Colors.white;

    // ✅ NEW: قيمة الـ Specs (Regional Specs) دلوقتي بتتعرض قبل الـ Millage
    // مباشرة (بدل ما كانت جنب اسم السيارة والسنة زي قبل)، وبنفس شرط
    // الإخفاء القديم (فاضية أو = 'Rent' تتجاهل).
    final String specsValue = post.regionalSpecs ?? '';
    final String specsSegment = specsValue.isNotEmpty && specsValue != 'Rent'
        ? ' | $specsValue'
        : '';

    // ❌ Engine Aspirated و Litters اتعمللهم كومنت عشان مبقوش يظهروا في
    // البوست حاليًا، بدل ما يتمسحوا خالص عشان لو احتجنا نرجعهم تاني
    // بسهولة نشيل الكومنت بس.
    // final String engineAspiratedValue = (post.engineAspirated == "Naturally")
    //     ? ''
    //     : (post.engineAspirated != null ? ' | ${post.engineAspirated}' : '');

    return Container(
      // ✅ FIX: width: double.infinity عشان الخلفية البيضاء تملأ عرض
      // الكونتينر بالكامل مش بس عرض النص/المحتوى (Container من غير width
      // بيعمل shrink-wrap حوالين الـ child لو مفيش حد أعلى بيجبره ياخد
      // العرض الكامل، زي لما CarDetails بتتحط من غير Expanded).
      width: double.infinity,
      color: containerColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // السطر الأول
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 38.w,
                  height: 18.h,
                  // ✅ FIX: إزالة الخلفية البيضاء عشان تبقى شفافة لكل الماركات بدون تمييز
                  child: _buildCarMakeLogo(context, placeholderColor),
                ),
                horizontalSpace(4),
                AutoSizeText(
                  // ✅ قيمة specs بتتعرض هنا جنب السنة، بدون فواصل، وبنفس حجم وفونت باقي السطر
                  // '${post.carMake ?? ''} ${post.carModel ?? ''} ${post.carTrim ?? ''} ${post.modelYear?.toInt() ?? ''}${specsValue.isNotEmpty && specsValue != 'Rent' ? ' $specsValue' : ''}',
                  '${post.carMake ?? ''} ${post.carModel ?? ''} ${post.carTrim ?? ''} ${post.modelYear?.toInt() ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bfontpostcardetails(
                    context,
                  ).copyWith(fontSize: 14.sp),
                ),
              ],
            ),
          ),

          SizedBox(height: 4.h),

          // السطر الثاني
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.gasPump,
                      size: 10.w,
                      color: iconColor,
                    ),
                    AutoSizeText(
                      ' ${post.fuel ?? ''} ',
                      style: TextStyles.pfontsectionfuelnotbold(context),
                    ),
                    Image.asset(
                      'assets/images/gearbox.png',
                      width: 10.w,
                      height: 10.h,
                      color: iconColor,
                    ),
                    AutoSizeText(
                      ' ${post.transmission ?? ''}',
                      style: TextStyles.pfontsectionfuelnotbold(context),
                    ),
                  ],
                ),

                // !(isrent ?? false)
                //     ? _buildSeparatedText(
                //         text:
                //             post.engineAspirated == "Electric" ||
                //                 post.fuel == "Electric"
                //             ? ' | ${post.driveSystem ?? ''}$engineAspiratedValue | ${post.millageKm ?? ''} $millageMill'
                //             : ' | ${post.driveSystem ?? ''} | ${post.litters ?? ''} | ${post.cylinder ?? ''}$engineAspiratedValue | ${post.millageKm ?? ''} $millageMill',
                //         baseStyle: TextStyles.pfontsectionfuelnotbold(
                //           context,
                //         ).copyWith(color: separatorColor),
                //         barColor: barColor,
                //       )
                //     : _buildSeparatedText(
                //         text:
                //             post.engineAspirated == "Electric" ||
                //                 post.fuel == "Electric"
                //             ? ' | ${post.driveSystem ?? ''}$engineAspiratedValue | ${Seatsnumer ?? ''} ${S.of(context).seats}'
                //             : ' | ${post.driveSystem ?? ''} | ${post.litters ?? ''} | ${post.cylinder ?? ''}$engineAspiratedValue | ${Seatsnumer ?? ''} ${S.of(context).seats}',
                //         baseStyle: TextStyles.pfontsectionfuelnotbold(
                //           context,
                //         ).copyWith(color: separatorColor),
                //         barColor: barColor,
                //       ),
                !(isrent ?? false)
                    ? _buildSeparatedText(
                        text:
                            post.engineAspirated == "Electric" ||
                                post.fuel == "Electric"
                            // ✅ FIX: شيلنا engineAspiratedValue، وضفنا
                            // specsSegment قبل الـ millage مباشرة
                            ? ' | ${post.driveSystem ?? ''}$specsSegment | ${post.millageKm ?? ''} $millageMill'
                            // ✅ FIX: شيلنا post.litters و engineAspiratedValue،
                            // وضفنا specsSegment قبل الـ millage
                            : ' | ${post.driveSystem ?? ''} | ${post.cylinder ?? ''}$specsSegment | ${post.millageKm ?? ''} $millageMill',
                        baseStyle: TextStyles.pfontsectionfuelnotbold(
                          context,
                        ).copyWith(color: separatorColor),
                        barColor: barColor,
                      )
                    : _buildSeparatedText(
                        text:
                            post.engineAspirated == "Electric" ||
                                post.fuel == "Electric"
                            // ✅ FIX: شيلنا engineAspiratedValue من فرع الـ Rent
                            // برضو (طلب عام إن القيمتين ميظهروش خالص)
                            ? ' | ${post.driveSystem ?? ''} | ${Seatsnumer ?? ''} ${S.of(context).seats}'
                            // ✅ FIX: شيلنا post.litters و engineAspiratedValue
                            : ' | ${post.driveSystem ?? ''} | ${post.cylinder ?? ''} | ${Seatsnumer ?? ''} ${S.of(context).seats}',
                        baseStyle: TextStyles.pfontsectionfuelnotbold(
                          context,
                        ).copyWith(color: separatorColor),
                        barColor: barColor,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ NEW: بيبني نفس الـ AutoSizeText بتاع السطر التاني، لكن بيلوّن كل
  /// علامة "|" بمفردها بلون مختلف (barColor) من غير ما يأثر على باقي النص
  /// أو باقي الـ style (نفس الفونت، نفس الحجم، نفس باقي الألوان زي ما هي).
  Widget _buildSeparatedText({
    required String text,
    required TextStyle baseStyle,
    required Color barColor,
  }) {
    final List<InlineSpan> spans = [];
    // ✅ بيقسم النص على "|" مع الاحتفاظ بيها كجزء منفصل عشان نستبدلها بخط مرسوم
    final parts = text.split('|');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        spans.add(TextSpan(text: parts[i], style: baseStyle));
      }
      // ✅ FIX FINAL: AutoSizeText بيقيس النص بـ TextPainter عادي ومش بيدعم
      // WidgetSpan (بيعمل crash: 'dimensions != null')، فبدل ما نرسم
      // Container، بنستخدم حرف Unicode لخط عمودي "تقيل" (Heavy Vertical Bar)
      // بدل الـ "|" العادي الرفيع. الحرف ده نص عادي 100% (متوافق تمامًا مع
      // AutoSizeText) لكنه بيتصمم في كل الفونتات كخط سميك واضح، فهيبان فرق
      // حقيقي وملموس عن باقي النص.
      if (i != parts.length - 1) {
        spans.add(
          TextSpan(
            text: '│',
            style: baseStyle.copyWith(
              color: barColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
    }

    return AutoSizeText.rich(TextSpan(children: spans), maxLines: 1);
  }

  /// Builds the car make logo, supporting both raster images and SVG.
  /// ✅ FIX: بدون أي خلفية (شفافة) لكل الماركات بدلاً من ColoredBox الأبيض
  Widget _buildCarMakeLogo(BuildContext context, Color placeholderColor) {
    final url = '${ApiConstants.imageApi}${postModel!.imageCarMake}';
    final isSvg = url.toLowerCase().endsWith('.svg');

    const headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};

    if (isSvg) {
      return SvgPicture.network(
        url,
        headers: headers,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => Center(
          child: FaIcon(
            FontAwesomeIcons.car,
            size: 18,
            color: placeholderColor,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      httpHeaders: headers,
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (context, url) => Center(
        child: FaIcon(FontAwesomeIcons.car, size: 18, color: placeholderColor),
      ),
      errorWidget: (context, url, error) =>
          FaIcon(FontAwesomeIcons.car, size: 14, color: placeholderColor),
    );
  }
}
