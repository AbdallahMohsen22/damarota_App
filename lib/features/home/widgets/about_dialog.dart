import 'package:damarota_new/features/home/widgets/showgeneral_dialog.dart';
import 'package:damarota_new/features/home/widgets/star_evaluation.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../cubit/UserEvaluation_cubit/Userevaluation_cubit.dart';

void aboutDialog(BuildContext context) {
  showBottomDialog(
    context: context,
    child: _AboutSheetContent(),
  );
}

class _AboutSheetContent extends StatelessWidget {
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
                S.of(context).about,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontFamily: 'Jannah',
                  letterSpacing: -.3,
                ),
              ),
            ),

            verticalSpace(4),

            // Copyright
            Center(
              child: Text(
                S.of(context).copyright(DateTime.now().year),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ColorsManager.secondaryText(context),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            verticalSpace(10),

            // Gold divider
            _GoldDivider(),

            verticalSpace(10),

            // Stars
            BlocProvider(
              create: (_) => UserEvaluationCubit(),
              child: StarEvaluationWidget(userId: uId),
            ),

            verticalSpace(14),

            // ── Scrollable body ───────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero headline
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: S.of(context).allRoadsLeadTo,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                                fontFamily: 'Jannah',
                              ),
                            ),
                            TextSpan(
                              text: ' ${S.of(context).damarota}',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFA67F62),
                                fontFamily: 'Jannah',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    verticalSpace(16),

                    _SectionHeading(text: S.of(context).damarotaMotorBusiness),
                    verticalSpace(6),
                    _BodyParagraph(
                        text: S
                            .of(context)
                            .yourOneStopSocialPlatformForTheRealMotorWorld),
                    _BodyParagraph(
                        text: S
                            .of(context)
                            .ourPlatformConnectsVisitorsAndPotentialCustomersWithIndividualSubscribersAndBusinesses),
                    _BodyParagraph(
                        text: S
                            .of(context)
                            .weAimToBuildADigitalCommunityAmongVisitorsFollowersAndSubscribers),
                    _BodyParagraph(
                        text: S
                            .of(context)
                            .ourDigitalHubSpecializesInAutomotiveBusinessInTheGulfAndMiddleEast),

                    verticalSpace(18),
                    _GoldDivider(),
                    verticalSpace(14),

                    // Business cities
                    _SectionHeading(
                        text: S.of(context).damaroctaBusinessCities),
                    verticalSpace(10),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        S.of(context).cityTrade,
                        S.of(context).cityRental,
                        S.of(context).cityServices,
                        S.of(context).cityProfessions,
                        S.of(context).cityIndustry,
                        S.of(context).cityImport,
                        S.of(context).cityExport,
                        S.of(context).cityDeals,
                        S.of(context).cityInvestment,
                        S.of(context).cityJobs,
                        S.of(context).cityMarketing,
                      ].map((sector) => _CityTag(label: sector)).toList(),
                    ),

                    verticalSpace(18),
                    _GoldDivider(),
                    verticalSpace(14),

                    _BodyParagraph(
                        text: S
                            .of(context)
                            .startYourJourneyWithARangeOfPackagesSuitableForIndividualsAndBusinesses),

                    // Packages
                    _PackageBlock(
                      title: S.of(context).smartLaunchFree,
                      bullets: [
                        S.of(context).startForFree,
                        S.of(context).forSeriousIndividualOwners,
                        S.of(context).postUnlimitedAds,
                        S.of(context).easyToUseAdvancedTools,
                        S
                            .of(context)
                            .noNeedForIntermediariesToBoostYourAdVisibility,
                        S.of(context).zeroCommissionDirectSale,
                      ],
                    ),
                    _PackageBlock(
                      title: S.of(context).professionalReachFree,
                      bullets: [
                        S.of(context).startForFree,
                        S.of(context).idealForTradersWithMobileOrFixedLocations,
                        S.of(context).postUnlimitedAds,
                        S.of(context).directCommunicationWithPotentialCustomers,
                        S.of(context).enjoyInteractivePackageFeatures,
                        S.of(context).zeroCommissionDirectSale,
                      ],
                    ),
                    _PackageBlock(
                      title: S.of(context).effectiveExcellenceFree,
                      bullets: [
                        S.of(context).startForFree,
                        S.of(context).bestForCommercialAndMarketingBrokers,
                        S.of(context).postUnlimitedAds,
                        S.of(context).getAllInteractivePackageFeatures,
                        S.of(context).directCommunicationWithPotentialCustomers,
                        S.of(context).zeroCommissionDirectSale,
                      ],
                    ),
                    _PackageBlock(
                      title: S.of(context).integratedSolution1AEDUnlimited,
                      bullets: [
                        S
                            .of(context)
                            .integratedBusinessSolutionsPackageAnnualCoFounderPartnerMembership,
                        S.of(context).perfectForShowroomsAuctionsAndCompanies,
                        S.of(context).postAdsWithUnlimitedPermissions,
                        S.of(context).servicesWithAdvancedMarketingTools,
                        S.of(context).oneAEDPerDayForAYear,
                        S.of(context).refundForLackOfEngagement,
                        S.of(context).zeroCommissionDirectSale,
                      ],
                    ),

                    verticalSpace(10),

                    Center(
                      child: Text(
                        S.of(context).boostYourAutomotiveBusiness,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFA67F62),
                          height: 1.5,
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

// ── Reusable sub-widgets ──────────────────────────────────────────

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

class _SectionHeading extends StatelessWidget {
  final String text;
  const _SectionHeading({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFA67F62),
        fontFamily: 'Jannah',
      ),
    );
  }
}

class _BodyParagraph extends StatelessWidget {
  final String text;
  const _BodyParagraph({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5.sp,
          color: ColorsManager.darkBlue(context).withOpacity(0.85),
          height: 1.65,
        ),
      ),
    );
  }
}

class _CityTag extends StatelessWidget {
  final String label;
  const _CityTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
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
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }
}

class _PackageBlock extends StatelessWidget {
  final String title;
  final List<String> bullets;
  const _PackageBlock({required this.title, required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalSpace(16),
        _SectionHeading(text: title),
        verticalSpace(8),
        ...bullets.map(
          (b) => Padding(
            padding: EdgeInsets.only(bottom: 5.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 5.h, right: 8.w, left: 2.w),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFB49076),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    b,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: ColorsManager.darkBlue(context).withOpacity(0.85),
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
