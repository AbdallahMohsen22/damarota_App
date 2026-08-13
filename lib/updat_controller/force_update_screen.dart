import 'dart:io';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class ForceUpdateScreen extends StatefulWidget {
  final String googlePlayLink;
  final String appleStoreLink;

  const ForceUpdateScreen({
    super.key,
    required this.googlePlayLink,
    required this.appleStoreLink,
  });

  @override
  State<ForceUpdateScreen> createState() => _ForceUpdateScreenState();
}

class _ForceUpdateScreenState extends State<ForceUpdateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _btnController;
  
  @override
  void initState() {
    super.initState();
    // أنيميشن بسيط لزر التحديث (نبض خفيف) لجذب الانتباه
    _btnController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
      lowerBound: 0.95,

      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _btnController.dispose();
    super.dispose();
  }

  Future<void> _openStoreApp() async {
    final link =
        Platform.isAndroid ? widget.googlePlayLink : widget.appleStoreLink;
    final uri = Uri.parse(link);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching store: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // تحديد الأيقونة بناءً على النظام
    final bool isAndroid = Platform.isAndroid;
    final IconData storeIcon = isAndroid ? Icons.android_rounded : Icons.apple;
    final Color primaryColor = ColorsManager.deepGold(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // 1. خلفية زخرفية ناعمة جداً
            Positioned(
              top: -100.h,
              right: -100.w,
              child: Container(
                width: 300.w,
                height: 300.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withOpacity(0.05),
                ),
              ),
            ),
            Positioned(
              bottom: -50.h,
              left: -50.w,
              child: Container(
                width: 200.w,
                height: 200.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withOpacity(0.08),
                ),
              ),
            ),

            // 2. المحتوى الرئيسي
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // خلفية بيضاء دائرية خلف اللوجو لضمان وضوحه
                          Container(
                            width: 140.w,
                            height: 140.w,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),

                          // أنيميشن التحديث (الطبقة الخارجية)
                          ScaleTransition(
                            scale: _btnController,
                            child: Container(
                              width: 160.w,
                              height: 160.w,
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.3),
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ),

                          // لوجو "عربية السحب" في القلب تماماً
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: Image.asset(
                              'assets/icon_lun.png',
                              width: 100.w, // حجم مناسب ليكون داخل الدائرة
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // العنوان
                    Text(
                      "Update Available",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                        letterSpacing: -0.5,
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // الوصف
                    Text(
                      "Please update to the latest version to continue using the app.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),

                    const Spacer(flex: 1),

                    // زر التحديث (النابض)
                    ScaleTransition(
                      scale: _btnController,
                      child: Container(
                        width: double.infinity,
                        height: 60.h,
                        margin: EdgeInsets.only(bottom: 100.h),
                        child: ElevatedButton(
                          onPressed: _openStoreApp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            elevation: 10,
                            shadowColor: primaryColor.withOpacity(0.4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(storeIcon, color: Colors.white, size: 28.sp),
                              SizedBox(width: 12.w),
                              Text(
                                "Update Now",
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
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
          ],
        ),
      ),
    );
  }
}
