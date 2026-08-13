import 'dart:io';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../../../core/widgets/damarota_logo.dart';
import '../../../profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../profile.dart';
import '../cubit/agreements_cubit.dart';
import '../enum/agreement_enum.dart';
import '../model/user_agreement_model.dart';
import 'damarota_contract.dart';
import 'damarota_contract_Arabic.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';

/// لو حابب تنقل الألوان لملف مستقل مفيش مشكلة
class DamarotaColors {
  static const Color matteBlack = Color(0xFF101010);
  static const Color dtAccent = Color(0xFFB5957C);
  static const Color dtGlow = Color(0xFFC0A288);
  static const Color dtDarker = Color(0xFF71533D);
  static const Color dtAyod = Color(0xFF3C486B);
  static const Color whiteBackground = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF0F0F0);
  static const Color contentGray = Color(0xFFF8F8F8);
}

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final double fontSize;
  final bool bold;
  final bool tight;

  const FeatureItem({
    required this.icon,
    required this.text,
    this.fontSize = 12,
    this.bold = false,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: tight
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: DamarotaColors.dtAccent),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: tight ? 1 : 0),
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize.sp,
                height: 1.1,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: DamarotaColors.matteBlack,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CompactLineItem extends StatelessWidget {
  final String text;

  const CompactLineItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 7.sp,
        fontWeight: FontWeight.bold,
        color: DamarotaColors.matteBlack,
        height: 1.1,
      ),
    );
  }
}

class CompactLineDivider extends StatelessWidget {
  const CompactLineDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        '|',
        style: TextStyle(fontSize: 10, color: Color(0xFF888888)),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color.fromARGB(51, 181, 149, 124),
            width: 1,
          ),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w900,
          color: DamarotaColors.dtAccent,
        ),
      ),
    );
  }
}

class FeatureChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const FeatureChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: DamarotaColors.matteBlack),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: DamarotaColors.matteBlack,
            ),
          ),
        ),
      ],
    );
  }
}

class FeatureColumn extends StatelessWidget {
  final List<String> items;

  const FeatureColumn({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check,
                    size: 12.sp,
                    color: DamarotaColors.matteBlack,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: DamarotaColors.matteBlack,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class SignatureBox extends StatelessWidget {
  final String label;
  final bool isContract;
  final String fullName;

  const SignatureBox({
    required this.label,
    this.isContract = false,
    required this.fullName,
  });

  @override
  Widget build(BuildContext context) {
    print(isContract);
    print(fullName);

    return Column(
      children: [
        // Simple solid line (for dashed, استخدم CustomPainter لو حبيت)
        !isContract
            ? Text(
                label == 'First Party' || label == 'الطرف الأول'
                    ? 'Damarota Portal'
                    : '${fullName}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: DamarotaColors.matteBlack,
                ),
              )
            : Container(
                height: 30,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF777777), width: 1),
                  ),
                ),
              ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: DamarotaColors.matteBlack,
          ),
        ),
      ],
    );
  }
}

/// ======================
/// شاشة عقد الاشتراك
/// ======================

class SubscriberContractScreen extends StatefulWidget {
  final bool isContract;
  final String fullName;

  const SubscriberContractScreen({
    super.key,
    this.isContract = false,
    required this.fullName,
  });

  @override
  State<SubscriberContractScreen> createState() =>
      _SubscriberContractScreenState();
}

class _SubscriberContractScreenState extends State<SubscriberContractScreen> {
  final ScrollController _scrollController = ScrollController();
  bool isScrolledToEnd = false;
  bool isChecked = false;
  bool isArabic = false; // <-- حالة اللغة

  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> shareContractPreviewAsImage() async {
    try {
      final bytes = await _screenshotController.captureFromWidget(
        _buildSharableContractImage(),
        context: context,
        delay: const Duration(milliseconds: 300),
        pixelRatio: 4.0,
      );

      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/${isArabic ? 'damarota_ar_signed' : 'damarota_en_signed'}.png',
      );

      await file.writeAsBytes(bytes, flush: true);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: isArabic ? 'عقد الاشتراك' : 'Subscription Contract');
    } catch (e) {
      debugPrint('Image share error: $e');
      Constants.showToast(
        msg: isArabic ? 'فشل في مشاركة العقد' : 'Failed to share contract',
      );
    }
  }

  Widget _buildSharableContractImage() {
    final assetPath = isArabic
        ? 'assets/images/damarota_ar.png'
        : 'assets/images/damarota_en.png';

    return Material(
      color: Colors.white,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: SizedBox(
          width: 500,
          child: Stack(
            children: [
              Image.asset(assetPath, width: 500, fit: BoxFit.contain),

              // First Party Name
              Positioned(
                bottom: isArabic ? 56 : 58,
                left: isArabic ? null : 55,
                right: isArabic ? 52 : null,
                width: isArabic ? 120 : 120,
                child: Text(
                  isArabic ? 'داماروتا' : 'Damarota Portal',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isArabic ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    color: DamarotaColors.matteBlack,
                  ),
                ),
              ),

              // Second Party Name
              Positioned(
                bottom: isArabic ? 56 : 58,
                left: isArabic ? 52 : null,
                right: isArabic ? null : 55,
                width: isArabic ? 120 : 120,
                child: Text(
                  widget.fullName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isArabic ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    color: DamarotaColors.matteBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset >=
          _scrollController.position.maxScrollExtent) {
        setState(() {
          isScrolledToEnd = true;
        });
      }
    });
    // ملاحظة: fetchAgreementsStatus بيتم من الـ BlocProvider الخارجي حسب كلامك
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: widget.isContract ? null : _buildAppBar(context),
      body: BlocConsumer<AgreementsCubit, AgreementsState>(
        listener: (context, state) async {
          if (state is AgreementsError) {
            Constants.showErrorDialog(context: context, msg: state.message);
          } else if (state is AgreementsLoaded) {
            final contractStatus = state.agreement.contractStatus;
            if (contractStatus != null &&
                contractStatus != SubscriptionStepStatus.NotStarted) {
              await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Notice"),
                  content: const Text(
                    "Contract has already been submitted and is awaiting admin approval. You cannot return to this page.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: GetProfileCubit()..getProfile(uId!),
                              child: const ProfileScreen(),
                            ),
                          ),
                        );
                      },
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is AgreementsLoading || state is AgreementsInitial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    isArabic ? "جاري التحميل..." : "Loading...",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AgreementsLoaded) {
            final agreement = state.agreement;
            if (agreement.contractStatus == null ||
                agreement.contractStatus == SubscriptionStepStatus.NotStarted) {
              return _buildContractBody(context, agreement);
            } else {
              return Center(
                child: Text(
                  isArabic
                      ? "تم إرسال العقد مسبقًا وينتظر الموافقة."
                      : "Contract is already submitted and awaiting approval.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }
          }

          return Center(
            child: Text(
              isArabic
                  ? "فشل في تحميل بيانات الاتفاق."
                  : "Failed to load agreement data.",
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                color: Theme.of(context).colorScheme.primary,
                onPressed: () => Navigator.pop(context),
              ),
              const DamarotaAppBarLogo(),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: Text(
              isArabic ? 'عقد الاشتراك' : 'Subscription Contract',
              style: TextStyle(
                // color: ColorsManager.deepGold(context),
                foreground: ColorsManager.deepGoldPaint(context),

                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.share,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () async {
              await shareContractPreviewAsImage();
            },
          ),
          IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.language,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              setState(() {
                isArabic = !isArabic;
                isChecked = false;
                isScrolledToEnd = false;
                if (_scrollController.hasClients) {
                  _scrollController.jumpTo(0);
                }
              });
            },
            tooltip: isArabic ? 'Switch to English' : 'التبديل إلى العربية',
          ),
        ],
      ),
    );
  }

  Widget _buildContractBody(
    BuildContext context,
    UserAgreementModel agreement,
  ) {
    // النصوص لسه موجودة تحت لو حابب تستخدمها لاحقًا
    // final textToShow = isArabic ? _contractTextArabic : _contractText;

    return Padding(
      padding: EdgeInsets.all(16.0.w),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5.w,
                ),
              ),
              padding: EdgeInsets.all(8.w),
              child: Scrollbar(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: isArabic
                      ? ContractImageWithSignatures(
                          image: const AssetImage(
                            'assets/images/damarota_ar.png',
                          ),
                          imageAspectRatio: 961 / 1600,
                          firstPartyName: 'داماروتا',
                          secondPartyName: widget.fullName,
                          firstPartyXFraction: 0.732,
                          secondPartyXFraction: 0.273,
                          signatureYFraction: 0.897,
                        )
                      : ContractImageWithSignatures(
                          image: const AssetImage(
                            'assets/images/damarota_en.png',
                          ),
                          imageAspectRatio: 967 / 1600,
                          firstPartyName: 'Damarota Portal',
                          secondPartyName: widget.fullName,
                          firstPartyXFraction: 0.273,
                          secondPartyXFraction: 0.731,
                          signatureYFraction: 0.897,
                        ),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          if (isScrolledToEnd && widget.isContract)
            Row(
              children: [
                Checkbox(
                  checkColor: Colors.white,
                  activeColor: Theme.of(context).colorScheme.primary,
                  value: isChecked,
                  onChanged: (val) {
                    setState(() {
                      isChecked = val ?? false;
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'أوافق وأوقع على هذا الاتفاقية كطرف ثاني.'
                        : 'I accept and sign this agreement as the Second Party.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
          SizedBox(height: 10.h),
          if (widget.isContract)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).textTheme.bodyLarge!.color,
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: isChecked ? () => _submitContract(context) : null,
              child: Text(
                isArabic ? 'تأكيد وإرسال' : 'Confirm and Send',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  void _submitContract(BuildContext context) async {
    final userId = uId;
    if (userId == null) return;

    await context.read<AgreementsCubit>().submitContract(userId);

    if (mounted) {
      Constants.showToast(
        msg: isArabic ? 'تم إرسال العقد بنجاح!' : 'Contract sent successfully!',
      );
    }
  }

  // لسه محتفظين بالنصوص لو احتجتها في مكان تاني أو في نسخة تانية من الشاشة

  final String _contractText =
      '''
*Unlimited 1 Dirham Package*

*Founding Partner Membership Features*

*Package Features:*

1. *Advertising 1 AED x 365 Days*
    - Unlimited ads Numbers
    - Unlimited ad validity
    - Unlimited ad images

2. *Ad Services Free x 60 Days*
    - Unlimited ad editing
    - Unlimited ad republishing
    - Unlimited ad highlighting
    - Ad likes
    - Ad shares
    - Ad ‘Beeb’ service
    - Ad saving
    - Ad views
    - WhatsApp contact
    - Phone contact

3. *Posts 1 AED x 365 Days*
    - Unlimited trending posts
    - Unlimited flash posts
    - Unlimited turbo posts

4. *Post Services Free x 60 Days*
    - Unlimited post editing
    - Unlimited post republishing
    - Unlimited post promotion
    - Post likes
    - Post shares
    - Post ‘Beeb’ service
    - Post views
    - WhatsApp contact
    - Phone contact
    - Special post list section

5. *Subscriber Features  Free x 60 Days*
    - Follower subscriptions
    - Friend additions
    - Real followers
    - Personalized subscriber page
    - Detailed notification reception
    - Detailed statistics report
    - Interaction with all platform sections
    - Special subscriber section (About Us)
    - Personalized business page with logo
    - Exclusive similar ads
    - Ad visibility in export section
    - Advanced voice search
    - Advanced (Motor World) search
    - Tweet ad display service
    - Price display in AED and USD

6. *Subscriber Services  Free x 60 Days*
    - Increase your customer base
    - Effective subscription management
    - Guarantee of real customers
    - Ad marketing guarantee
    - Priority search guarantee
    - Protection against fake
      interactions guarantee
    - Ad reporting service
    - Membership account verification

7. *Direct Services Free x 60 Days*
    - Specialized account manager
    - Ad additions
    - Post additions
    - Ad promotion
    - Post promotion
    - Usage training
    - Periodic account maintenance
    - Direct assistance
    - Special download representative

*Agreement*

Both parties agree that the First Party will create a membership account (Business Subscriber) and activate the Unlimited Services Package (1 Dirham Package)..

*Credibility is our starting point in the market.*

*Terms:*

- The Second Party shall pay only half the package value and shall be exempt from the second half if the subscriber's ads are not interacted with..

*First Party:* Damarota Portal

*Second Party:* ${userName}
''';

  final String _contractTextArabic =
      '''
*باقة واحد درهم اللا محدودة*

*ميزات عضوية الشريك المؤسس*

*شرائح الباقة:*

1. *الإعلان 1 درهم x 365 يوم*
    - عدد الإعلانات (غير محدود)
    - صلاحية الإعلانات (غير محدود)
    - عدد صور الإعلان (غير محدود)

2. *خدمات الإعلان مجانا x 60 يوم*
    - تعديل الإعلان (غير محدود)
    - إعادة نشر الإعلان (غير محدود)
    - تمييز الإعلان (غير محدود)
    - إعجاب بالإعلان
    - مشاركات الإعلان
    - خدمة بييب الإعلان
    - حفظ الإعلان
    - مشاهدات الإعلان
    - تواصل واتساب
    - تواصل اتصال

3. *المنشور 1 درهم x 365 يوم*
    - منشورات تريند (غير محدود)
    - منشورات فلاش (غير محدود)
    - منشورات تيربو (غير محدود)

4. *خدمات المنشور مجانا x 60 يوم*
    - تعديل المنشور (غير محدود)
    - إعادة نشر المنشور (غير محدود)
    - ترويج منشورات (غير محدود)
    - إعجاب بالمنشور
    - مشاركات المنشور
    - خدمة بييب المنشور
    - مشاهدات المنشور
    - تواصل واتساب
    - تواصل اتصال
    - قسم خاص لقائمة المنشورات

5. *ميزات المشترك مجانا x 60 يوم*
    - متابعة مشتركين
    - إضافة أصدقاء
    - متابعين حقيقيين
    - صفحة خاصة للمشترك
    - استقبال إشعارات مفصلة
    - تقرير إحصائيات مفصل
    - التفاعل مع كل أقسام المنصة
    - قسم خاص للمشترك (من نحن)
    - صفحة خاصة لأعمالك مع الشعار
    - إعلانات مشابهة حصرية
    - ظهور إعلاناتك في قسم التصدير
    - البحث الصوتي المتقدم
    - بحث (موتر ورلد) المتقدم
    - خدمة تويت عرض الإعلان
    - عرض السعر بعملتين درهم ودولار

6. *خدمات المشترك مجانا x 60 يوم*
    - زيادة قاعدة عملائك
    - إدارة الاشتراك بفاعلية
    - ضمان عملاء حقيقيين
    - ضمان تسويق الإعلانات
    - ضمان أولوية البحث
    - ضمان حماية ضد تفاعلات وهمية
    - خدمة الإبلاغ عن الإعلان
    - توثيق حساب العضوية

7. *خدمات مباشرة مجانا x 60 يوم*
    - مدير حساب متخصص
    - إضافة إعلانات
    - إضافة منشورات
    - ترويج إعلاناتك
    - ترويج منشوراتك
    - تدريب كيفية الاستخدام
    - صيانة دورية للحساب
    - المساعدة المباشرة
    - مندوب خاص للتنزيلات

*الاتفاق:*

اتفق الطرفان على أن يقوم الطرف الأول بإنشاء حساب عضوية (مشترك تجاري) وتفعيل خدمات (باقة واحد درهم) اللا محدودة.

*المصداقية عنوان انطلاقنا في سوق العمل.*

*الشروط:*

- الطرف الثاني يدفع فقط نصف قيمة الباقة ويُعفى من النصف الثاني في حال لم يتم التفاعل مع إعلانات المشترك.

*الطرف الأول:* داماروتا مجمع التعامل 
الإلكتروني

*الطرف الثاني:* ${userName}
''';
}

class ContractImageWithSignatures extends StatelessWidget {
  final ImageProvider image;
  final double imageAspectRatio; // width / height
  final String firstPartyName;
  final String secondPartyName;
  final double firstPartyXFraction;
  final double secondPartyXFraction;
  final double signatureYFraction;

  const ContractImageWithSignatures({
    super.key,
    required this.image,
    required this.imageAspectRatio,
    required this.firstPartyName,
    required this.secondPartyName,
    required this.firstPartyXFraction,
    required this.secondPartyXFraction,
    required this.signatureYFraction,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: imageAspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          Widget signature(double xFraction, String text) {
            return Positioned(
              top: signatureYFraction * h,
              left: xFraction * w,
              child: FractionalTranslation(
                translation: const Offset(-0.5, 0), // يوسّط النص حول الإحداثية
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 0.011 * h,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),
            );
          }

          return Stack(
            children: [
              Image(image: image, width: w, height: h, fit: BoxFit.fill),
              signature(firstPartyXFraction, firstPartyName),
              signature(secondPartyXFraction, secondPartyName),
            ],
          );
        },
      ),
    );
  }
}
