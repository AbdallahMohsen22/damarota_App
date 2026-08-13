import 'package:flutter/material.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/screens/sub_contract_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DamarotaPackageCardArabic extends StatelessWidget {
  final bool isContract;
  final String fullName;
  const DamarotaPackageCardArabic({super.key, this.isContract = false,  this.fullName=''});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // ← RTL
      textDirection: TextDirection.rtl,
      child: Center(
        child: Container(
          decoration: const BoxDecoration(
            color: DamarotaColors.whiteBackground,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            decoration: BoxDecoration(
              color: DamarotaColors.lightGray,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DamarotaColors.dtDarker),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromARGB(51, 181, 149, 124),
                  blurRadius: 25,
                  offset: Offset(0, 0),
                ),
                BoxShadow(
                  color: Color.fromARGB(51, 0, 0, 0),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                const SizedBox(height: 8),
                _buildPackageSection(),
                const SizedBox(height: 16),
                _buildAdsSection(),
                const SizedBox(height: 4),
                _buildPostsSection(),
                const SizedBox(height: 8),
                _buildFooter(),
                const SizedBox(height: 8),
                _buildSignatureSection(fullName),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- HEADER -----------------

  static Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'داماروتا',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            color: DamarotaColors.matteBlack,
            shadows: const [
              Shadow(
                blurRadius: 5,
                color: DamarotaColors.dtAccent,
                offset: Offset(0, 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                DamarotaColors.dtAccent,
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'منصة اجتماعية متكاملة لمجال المركبات',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w900,
            color: DamarotaColors.matteBlack,
            shadows: const [
              Shadow(
                blurRadius: 5,
                color: DamarotaColors.dtAccent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
         Text(
          'وجهتك الوحيدة لعالم المركبات الحقيقي… من التجارة وحتى الاستثمار',
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
            color: DamarotaColors.matteBlack,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  // ---------------- PACKAGE SECTION -----------------

  static Widget _buildPackageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // عنوان الباقة
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: DamarotaColors.matteBlack,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(127, 181, 149, 124),
                blurRadius: 15,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child:  Center(
            child: Text(
              'باقة الحلول التجارية المتكاملة – غير محدودة',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: DamarotaColors.whiteBackground,
                fontSize: 12.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              flex: 35,
              child: Row(
                children: [
                  Text(
                    '1',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: DamarotaColors.matteBlack,
                      shadows: const [
                        Shadow(
                          blurRadius: 5,
                          color: DamarotaColors.dtAccent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'درهم يومياً',
                      maxLines: 2,
                      overflow: TextOverflow.visible,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: DamarotaColors.matteBlack,
                        shadows: const [
                          Shadow(
                            blurRadius: 5,
                            color: DamarotaColors.dtAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              flex: 65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FeatureItem(
                    icon: Icons.work_outline,
                    text: 'مثالية للمعارض والمزادات والشركات',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                  FeatureItem(
                    icon: Icons.article_outlined,
                    text: 'أنشر إعلاناتك بصلاحية غير محدودة',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                  FeatureItem(
                    icon: Icons.tune,
                    text: 'أدوات تسويق متقدمة وسهلة الاستخدام',
                    fontSize: 10,
                    bold: true,
                    tight: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Boost banner
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: DamarotaColors.matteBlack,
            borderRadius: BorderRadius.circular(8),
          ),
          child:  Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.rocket_launch_outlined,
                  size: 20, color: DamarotaColors.whiteBackground),
              SizedBox(width: 8),
              Text(
                'عزّز تجارتك في عالم المركبات الآن!',
                style: TextStyle(
                  color: DamarotaColors.whiteBackground,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Compact line
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          decoration: BoxDecoration(
            color: Color.fromARGB(51, 181, 149, 124),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CompactLineItem('0% عمولة مبيعات'),
              CompactLineDivider(),
              CompactLineItem('1 درهم يومياً لمدة سنة'),
              CompactLineDivider(),
              CompactLineItem('استرجاع في حالة عدم النشاط'),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- ADS SECTION -----------------

  static Widget _buildAdsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: const BoxDecoration(
            color: DamarotaColors.dtAccent,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child:  Row(
            children: [
              Icon(Icons.campaign_outlined,
                  size: 20, color: DamarotaColors.matteBlack),
              SizedBox(width: 8),
              Text(
                'مزايا وخدمات الإعلانات',
                style: TextStyle(
                  color: DamarotaColors.matteBlack,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: DamarotaColors.contentGray,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(8)),
            border: Border.all(
              color: DamarotaColors.dtAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            children: const [
              SectionTitle('المزايا الأساسية:'),
              SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'نشر إعلانات غير محدود',
                  ),
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'صور إعلانات غير محدودة',
                  ),
                  FeatureChip(
                    icon: Icons.check_circle_outline,
                    text: 'صلاحية غير محدودة للإعلان',
                  ),
                ],
              ),
              SizedBox(height: 10),
              SectionTitle('الخدمات التفاعلية والترويجية:'),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'تعديل الإعلانات بدون حدود',
                        'تحديث الإعلانات بلا حدود',
                        'إعلانات مميزة غير محدودة',
                        'الإعجاب بالإعلانات',
                        'مشاركة الإعلانات',
                        'خدمة تعزيز الإعلان',
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'حفظ الإعلانات',
                        'عدد المشاهدات',
                        'التواصل عبر واتساب',
                        'الاتصال الهاتفي',
                        'نشر تلقائي عبر تويتر',
                        'خدمة "بيب" (إشارة لصديق)',
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- POSTS SECTION -----------------

  static Widget _buildPostsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: const BoxDecoration(
            color: DamarotaColors.dtAccent,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child:  Row(
            children: [
              Icon(Icons.rss_feed_outlined,
                  size: 20, color: DamarotaColors.matteBlack),
              SizedBox(width: 8),
              Text(
                'مزايا وخدمات المنشورات',
                style: TextStyle(
                  color: DamarotaColors.matteBlack,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: DamarotaColors.contentGray,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(8)),
            border: Border.all(
              color: DamarotaColors.dtAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            children: const [
              SectionTitle('المزايا الأساسية:'),
              SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FeatureChip(
                    icon: Icons.bolt_outlined,
                    text: 'منشورات ترند غير محدودة',
                  ),
                  FeatureChip(
                    icon: Icons.battery_charging_full_outlined,
                    text: 'منشورات فلاش غير محدودة',
                  ),
                  FeatureChip(
                    icon: Icons.speed_outlined,
                    text: 'منشورات تربو غير محدودة',
                  ),
                ],
              ),
              SizedBox(height: 10),
              SectionTitle('الخدمات التفاعلية والترويجية:'),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'تعديل المنشورات بلا حدود',
                        'تحديث المنشورات بلا حدود',
                        'إعادة نشر غير محدود',
                        'ترويج غير محدود',
                        'خدمة تعزيز المنشور',
                        'الإعجاب بالمنشور',
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: FeatureColumn(
                      items: [
                        'مشاركة المنشور',
                        'مشاهدات المنشور',
                        'التواصل عبر واتساب',
                        'الاتصال الهاتفي',
                        'صفحة عرض المنشورات',
                        'خدمة "بيب" – إشارة لصديق',
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- FOOTER -----------------

  static Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: DamarotaColors.dtAccent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DamarotaColors.dtDarker, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(76, 181, 149, 124),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: const [
          Text(
            'عضوية "شريك مؤسس"',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DamarotaColors.dtAyod,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'كل الطرق تؤدي إلى داماروتا',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DamarotaColors.dtAccent,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- SIGNATURE AREA -----------------

  static Widget _buildSignatureSection(String fullName) {
    return Column(
      children:  [
        SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: SignatureBox(label: 'الطرف الأول', fullName: fullName ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: SignatureBox(label: 'الطرف الثاني', fullName: fullName),
            ),
          ],
        ),
      ],
    );
  }
}
