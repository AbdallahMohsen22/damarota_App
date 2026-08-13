import 'package:damarota_new/features/home/widgets/showgeneral_dialog.dart';
import 'package:damarota_new/generated/assets.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
// const String _websiteUrl = 'https://damarota.com';
// const String _websiteLabel = 'Damarota.com';
// const String _whatsappUrl = 'https://wa.me/message/LMNRZCGIECFWG1';
// const String _facebookUrl =
//     'https://www.facebook.com/share/1CgLN8FShp/?mibextid=wwXIfr';
// const String _instagramUrl =
//     'https://www.instagram.com/damarotamotor?igsh=ejFoZzUweW1pazJu&utm_source=qr';
// const String _tiktokUrl =
//     'https://www.tiktok.com/@damarotamotor?_r=1&_t=ZS-95Tt4m3Ppcj';
// const String _threadsUrl = 'https://www.threads.com/@damarotamotor?invite=0';

const String _websiteUrl = 'https://damarota.com';
const String _websiteLabel = 'Damarota.com';
const String _whatsappUrl = 'https://api.whatsapp.com/send?phone=971525081585';
const String _facebookUrl = 'https://www.facebook.com/Damarotaportal';
const String _instagramUrl = 'https://www.instagram.com/damarotaportal';
const String _tiktokUrl = 'https://www.tiktok.com/@damarotaportal';
const String _threadsUrl = 'https://www.threads.com/@damarotaportal';

void contactDialog(BuildContext context) {
  showBottomDialog(context: context, child: _ContactSheetContent());
}

class _ContactSheetContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Drag handle ──────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(top: 12.h, bottom: 14.h),
                decoration: BoxDecoration(
                  color: ColorsManager.sofltGoldGrey2(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Title ────────────────────────────────────────
            Center(
              child: Text(
                S.of(context).contactUs,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontFamily: 'Jannah',
                  letterSpacing: -.3,
                ),
              ),
            ),

            verticalSpace(10),
            _GoldDivider(),
            verticalSpace(14),

            // ── Scrollable body ───────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Intro
                    Text(
                      S
                          .of(context)
                          .haveOurCommunityAtYourFingertipsWithDamarotaAppAvailableForFreeOnAndroidAndApple,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: ColorsManager.darkBlue(context),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.justify,
                    ),

                    verticalSpace(18),

                    // Website tile
                    InkWell(
                      onTap: () async => _launchExternalUrl(_websiteUrl),
                      borderRadius: BorderRadius.circular(14.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 13.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: ColorsManager.softGold(
                              context,
                            ).withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38.w,
                              height: 38.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFD2B095),
                                    Color(0xFFB49076),
                                    Color(0xFFA67F62),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Icon(
                                Icons.language_rounded,
                                color: Colors.black,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    S.of(context).youCanAlsoVisitOurWebsite,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ColorsManager.secondaryText(
                                        context,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _websiteLabel,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFA67F62),
                                      decoration: TextDecoration.underline,
                                      decorationColor: const Color(0xFFA67F62),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14.sp,
                              color: const Color(0xFFB49076),
                            ),
                          ],
                        ),
                      ),
                    ),

                    verticalSpace(12),

                    // WhatsApp tile
                    InkWell(
                      onTap: () async => _launchExternalUrl(_whatsappUrl),
                      borderRadius: BorderRadius.circular(14.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 13.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF7EE),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38.w,
                              height: 38.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.green.shade50,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.asset(
                                  Assets.whats_icon,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                _whatsAppCta(context),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14.sp,
                              color: Colors.green.shade400,
                            ),
                          ],
                        ),
                      ),
                    ),

                    verticalSpace(18),

                    // Social heading
                    Text(
                      S.of(context).visitOurSocialMediaSites,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.darkBlue(context),
                      ),
                    ),
                    verticalSpace(10),

                    // Social pills
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SocialPill(
                          label: S.of(context).instagram,
                          icon: FontAwesomeIcons.instagram,
                          url: _instagramUrl,
                        ),
                        _SocialPill(
                          label: S.of(context).facebook,
                          icon: FontAwesomeIcons.facebook,
                          url: _facebookUrl,
                        ),
                        _SocialPill(
                          label: S.of(context).tiktok,
                          icon: FontAwesomeIcons.tiktok,
                          url: _tiktokUrl,
                        ),
                        _SocialPill(
                          label: S.of(context).threads,
                          icon: FontAwesomeIcons.commentDots,
                          url: _threadsUrl,
                        ),
                      ],
                    ),

                    verticalSpace(22),

                    // QR card
                    _WhatsappQrCard(
                      isArabic: isArabic,
                      whatsappUrl: _whatsappUrl,
                    ),

                    verticalSpace(24),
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

// ── Social pill ───────────────────────────────────────────────────
class _SocialPill extends StatelessWidget {
  final String label;
  final FaIconData icon;
  final String url;
  const _SocialPill({
    required this.label,
    required this.icon,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () async => _launchExternalUrl(url),
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? Colors.grey.shade700 : Colors.blueGrey.shade100,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(
              icon,
              size: 16.sp,
              color: isDark
                  ? Colors.blueGrey.shade200
                  : Colors.blueGrey.shade600,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? Colors.blueGrey.shade100
                    : Colors.blueGrey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── WhatsApp QR card ──────────────────────────────────────────────
class _WhatsappQrCard extends StatelessWidget {
  final bool isArabic;
  final String whatsappUrl;
  const _WhatsappQrCard({required this.isArabic, required this.whatsappUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      decoration: BoxDecoration(
        // color: const Color(0xFF171717),
        // color: const Color(0xFFA67F62),
        gradient: const LinearGradient(
          colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          Text(
            S.of(context).scanMe,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFamily: 'Jannah',
            ),
          ),
          verticalSpace(16),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 4.h),
            decoration: BoxDecoration(
              // color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              // boxShadow: const [
              //   BoxShadow(
              //       color: Colors.black26,
              //       blurRadius: 18,
              //       offset: Offset(0, 8)),
              // ],
            ),
            child: Column(
              children: [
                Text(
                  'Damarota | داماروتا',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    fontFamily: 'Jannah',
                  ),
                ),
                verticalSpace(4),
                Text(
                  isArabic
                      ? 'حساب نشاط تجاري في واتساب'
                      : 'WhatsApp Business Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp, color: Colors.black38),
                ),
                verticalSpace(18),
                QrImageView(
                  data: whatsappUrl,
                  version: QrVersions.auto,
                  size: 200.w,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          verticalSpace(14),
          Text(
            isArabic
                ? 'يمكنك مسح هذا الرمز لبدء دردشة واتساب مع داماروتا.'
                : 'Scan this code to start a WhatsApp chat with Damarota.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────
class _GoldDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
        ),
      ),
    );
  }
}

Future<void> _launchExternalUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

String _whatsAppCta(BuildContext context) {
  return Localizations.localeOf(context).languageCode == 'ar'
      ? 'للاستفسارات تواصل معنا مباشرة عبر واتساب'
      : 'Chat with us directly on WhatsApp';
}
