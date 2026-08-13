import 'package:damarota_new/features/home/widgets/showgeneral_dialog.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';

void privacyDialog(BuildContext context) {
  showBottomDialog(
    context: context,
    child: _PrivacySheetContent(),
  );
}

class _PrivacySheetContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12, blurRadius: 16, offset: Offset(0, -4)),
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
                margin: EdgeInsets.only(top: 6.h, bottom: 6.h),
                decoration: BoxDecoration(
                  color: ColorsManager.sofltGoldGrey2(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Title ────────────────────────────────────────
            Center(
              child: Text(
                S.of(context).privacy,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontFamily: 'Jannah',
                  letterSpacing: -.3,
                ),
              ),
            ),

            verticalSpace(6),
            _GoldDivider(),
            verticalSpace(6),

            // ── Scrollable body ───────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero line
                    _PrivacyBlock(
                      text: S.of(context).yourPrivacyIsImportantToUs,
                      isBold: true,
                      fontSize: 15.sp,
                    ),
                    verticalSpace(12),
                    _GoldDivider(),
                    verticalSpace(14),

                    // Body paragraphs each in a tinted card
                    _PrivacyCard(
                      icon: Icons.info_outline_rounded,
                      text: S
                          .of(context)
                          .thisPrivacyPolicyExplainsHowWeCollectUseDiscloseAndSafeguardYourInformationWhenYouAccessOrUseOurApplication,
                    ),
                    verticalSpace(8),
                    _PrivacyCard(
                      icon: Icons.shield_outlined,
                      text: S
                          .of(context)
                          .weOnlyCollectDataThatIsNecessaryForTheOperationOfOurServices,
                    ),
                    verticalSpace(8),
                    _PrivacyCard(
                      icon: Icons.lock_outline_rounded,
                      text: S
                          .of(context)
                          .weDoNotSellOrShareYourPersonalInformationWithThirdPartiesWithoutYourConsent,
                    ),
                    verticalSpace(8),
                    _PrivacyCard(
                      icon: Icons.support_agent_outlined,
                      text: S
                          .of(context)
                          .ifYouHaveAnyQuestionsAboutOurPrivacyPracticesFeelFreeToContactUsThroughTheSupportSectionInTheApp,
                    ),

                    verticalSpace(18),
                    _GoldDivider(),
                    verticalSpace(16),

                    // Thank-you line
                    Center(
                      child: Text(
                        S.of(context).thankYouForTrustingUs,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFA67F62),
                          fontFamily: 'Jannah',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    verticalSpace(28),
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

// ── Privacy bold heading paragraph ───────────────────────────────
class _PrivacyBlock extends StatelessWidget {
  final String text;
  final bool isBold;
  final double? fontSize;
  const _PrivacyBlock({required this.text, this.isBold = false, this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.start,
      style: TextStyle(
        fontSize: fontSize ?? 13.5.sp,
        fontWeight: isBold ? FontWeight.w700 : FontWeight.normal,
        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.88),
        height: 1.65,
      ),
    );
  }
}

// ── Privacy icon card ────────────────────────────────────────────
class _PrivacyCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _PrivacyCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        // color: ColorsManager.sofltGoldGrey(context),
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: ColorsManager.softGold(context).withOpacity(0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(icon, size: 16.sp, color: Colors.black),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.85),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Gold divider ─────────────────────────────────────────────────
class _GoldDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFD2B095),
            Color(0xFFB49076),
            Color(0xFFA67F62),
          ],
        ),
      ),
    );
  }
}
