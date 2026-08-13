import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/auth/register/cubit/register_subsc_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/cubit/agreements_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/enum/agreement_enum.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/model/user_agreement_model.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/screens/damarota_contract.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/screens/damarota_contract_Arabic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../../core/widgets/damarota_logo.dart';

/// ✅ Theme-aware color helper class (replaces hardcoded DamarotaColors)
class DamarotaThemeColors {
  static Color matteBlack(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.white
          : const Color(0xFF101010);

  static Color dtAccent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFC0A288)
          : const Color(0xFFB5957C);

  static Color dtGlow(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFD4B66C)
          : const Color(0xFFC0A288);

  static Color dtDarker(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF8B7355)
          : const Color(0xFF71533D);

  static Color dtAyod(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF5A6B8E)
          : const Color(0xFF3C486B);

  static Color whiteBackground(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color lightGray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[800]!
          : const Color(0xFFF0F0F0);

  static Color contentGray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[900]!
          : const Color(0xFFF8F8F8);

  static Color dividerColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[700]!
          : const Color.fromARGB(51, 181, 149, 124);

  static Color signatureLineColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[600]!
          : const Color(0xFF777777);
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
      crossAxisAlignment:
          tight ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 14,
          color: DamarotaThemeColors.dtAccent(context),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: tight ? 1 : 0),
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                height: 1.1,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                // ✅ FIX: Theme-aware text color
                color: DamarotaThemeColors.matteBlack(context),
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
        fontSize: 9,
        fontWeight: FontWeight.bold,
        // ✅ FIX: Theme-aware text color
        color: DamarotaThemeColors.matteBlack(context),
        height: 1.1,
      ),
    );
  }
}

class CompactLineDivider extends StatelessWidget {
  const CompactLineDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        '|',
        style: TextStyle(
          fontSize: 10,
          // ✅ FIX: Theme-aware divider color
          color: DamarotaThemeColors.dividerColor(context),
        ),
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
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            // ✅ FIX: Theme-aware border color
            color: DamarotaThemeColors.dividerColor(context),
            width: 1,
          ),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          // ✅ FIX: Theme-aware accent color
          color: DamarotaThemeColors.dtAccent(context),
        ),
      ),
    );
  }
}

class FeatureChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const FeatureChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          // ✅ FIX: Theme-aware icon color
          color: DamarotaThemeColors.matteBlack(context),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              // ✅ FIX: Theme-aware text color
              color: DamarotaThemeColors.matteBlack(context),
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
                    size: 12,
                    // ✅ FIX: Theme-aware icon color
                    color: DamarotaThemeColors.matteBlack(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 11,
                        // ✅ FIX: Theme-aware text color
                        color: DamarotaThemeColors.matteBlack(context),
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

  const SignatureBox({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Simple solid line (for dashed, استخدم CustomPainter لو حبيت)
        Container(
          height: 30,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                // ✅ FIX: Theme-aware signature line color
                color: DamarotaThemeColors.signatureLineColor(context),
                width: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            // ✅ FIX: Theme-aware text color
            color: DamarotaThemeColors.matteBlack(context),
          ),
        ),
      ],
    );
  }
}

/// ======================
/// شاشة عقد الاشتراك
/// ======================
class ContractScreen extends StatefulWidget {
  final bool isRegistrationMode;

  const ContractScreen({super.key, this.isRegistrationMode = false});

  @override
  State<ContractScreen> createState() => _ContractState();
}

class _ContractState extends State<ContractScreen> {
  final ScrollController _scrollController = ScrollController();
  bool isScrolledToEnd = false;
  bool isChecked = false;
  bool isArabic = false; // <-- حالة اللغة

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
    // In registration mode, skip BlocConsumer and show contract directly
    if (widget.isRegistrationMode) {
      return Scaffold(
        // ✅ FIX: Theme-aware background
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: _buildAppBar(context),
        body: _buildContractBodyForRegistration(context),
      );
    }

    return Scaffold(
      // ✅ FIX: Theme-aware background
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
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
                  // ✅ FIX: Theme-aware dialog background
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  title: Text(
                    "Notice",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  content: Text(
                    "Contract has already been submitted and is awaiting admin approval. You cannot return to this page.",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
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
                      child: Text(
                        "OK",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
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
                    // ✅ FIX: Theme-aware progress indicator color
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    isArabic ? "جاري التحميل..." : "Loading...",
                    style: TextStyle(
                      fontSize: 14.sp,
                      // ✅ FIX: Theme-aware text color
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
                    // ✅ FIX: Theme-aware text color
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
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      // ✅ FIX: Theme-aware app bar background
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
                // ✅ FIX: Theme-aware icon color
                color: Theme.of(context).colorScheme.primary,
                onPressed: () => Navigator.pop(context),
              ),
              const DamarotaAppBarLogo(),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(right: 18.w),
            child: Text(
              isArabic ? 'عقد الاشتراك' : 'Subscription Contract',
              style: TextStyle(
                // color: ColorsManager.deepGold(context),
                foreground: ColorsManager.deepGoldPaint(context),

                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.language,
              // ✅ FIX: Theme-aware icon color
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

  Widget _buildContractBodyForRegistration(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0.w),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                // ✅ FIX: Theme-aware container background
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
                      ? const DamarotaPackageCardArabic()
                      : const DamarotaPackageCard(),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          if (isScrolledToEnd)
            Row(
              children: [
                Checkbox(
                  // ✅ FIX: Theme-aware checkbox colors
                  checkColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white,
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
                      // ✅ FIX: Theme-aware text color
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 13.sp,
                    ),
                  ),
                )
              ],
            ),
          SizedBox(height: 10.h),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              // ✅ FIX: Theme-aware button colors
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: isChecked ? () => _submitContract(context) : null,
            child: Text(
              isArabic ? 'تأكيد وحفظ' : 'Confirm and Save',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractBody(
      BuildContext context, UserAgreementModel agreement) {
    // النصوص لسه موجودة تحت لو حابب تستخدمها لاحقًا
    // final textToShow = isArabic ? _contractTextArabic : _contractText;
    return Padding(
      padding: EdgeInsets.all(16.0.w),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                // ✅ FIX: Theme-aware container background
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
                      ? const DamarotaPackageCardArabic()
                      : const DamarotaPackageCard(),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          if (isScrolledToEnd)
            Row(
              children: [
                Checkbox(
                  // ✅ FIX: Theme-aware checkbox colors
                  checkColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white,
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
                      // ✅ FIX: Theme-aware text color
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 13.sp,
                    ),
                  ),
                )
              ],
            ),
          SizedBox(height: 10.h),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              // ✅ FIX: Theme-aware button colors
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: isChecked ? () => _submitContract(context) : null,
            child: Text(
              isArabic ? 'تأكيد وإرسال' : 'Confirm and Send',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitContract(BuildContext context) async {
    // If in registration mode, store data instead of submitting
    if (widget.isRegistrationMode) {
      try {
        final registerCubit = RegisterSubsCubits.get(context);
        registerCubit.saveContractData(isChecked);
        if (mounted) {
          Constants.showToast(
              msg: isArabic ? 'تم حفظ بيانات العقد!' : 'Contract data saved!');
          Navigator.pop(context);
        }
      } catch (e) {
        // RegisterSubsCubits not available in context, try reading it
        try {
          final registerCubit = context.read<RegisterSubsCubits>();
          registerCubit.saveContractData(isChecked);
          if (mounted) {
            Constants.showToast(
                msg:
                    isArabic ? 'تم حفظ بيانات العقد!' : 'Contract data saved!');
            Navigator.pop(context);
          }
        } catch (e2) {
          // If still not available, show error
          if (mounted) {
            Constants.showErrorDialog(
              context: context,
              msg: 'Unable to save contract data. Please try again.',
            );
          }
        }
      }
      return;
    }
    // Normal flow: submit to server
    final userId = uId;
    if (userId == null) return;
    await context.read<AgreementsCubit>().submitContract(userId);
    if (mounted) {
      Constants.showToast(
          msg: isArabic
              ? 'تم إرسال العقد بنجاح!'
              : 'Contract sent successfully!');
    }
  }

  // لسه محتفظين بالنصوص لو احتجتها في مكان تاني أو في نسخة تانية من الشاشة
  final String _contractText = '''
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
- Ad 'Beeb' service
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
- Post 'Beeb' service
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

  final String _contractTextArabic = '''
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
