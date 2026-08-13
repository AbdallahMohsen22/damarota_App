import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/location_provider.dart';
import '../../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../../../core/widgets/trusted_seller_badge.dart';
import '../../../../../auth/register/cubit/register_subsc_cuibt.dart';
import 'package:damarota_new/generated/l10n.dart';

class ProfileDetailsWithCoverImage extends StatefulWidget {
  final bool? isIsVerified;
  final bool? isrent;
  final bool isVerifiedSeller;

  const ProfileDetailsWithCoverImage({
    super.key,
    this.isIsVerified = false,
    this.isrent = false,
    this.isVerifiedSeller = false,
  });

  @override
  State<ProfileDetailsWithCoverImage> createState() =>
      _ProfileDetailsWithCoverImageState();
}

class _ProfileDetailsWithCoverImageState
    extends State<ProfileDetailsWithCoverImage> {
  List<String> _groups(BuildContext context) => [
    S.of(context).bodyTypeMpv,
    S.of(context).bodyTypeCaravan,
    S.of(context).bodyTypeClassicCars,
    S.of(context).bodyTypeBus,
    S.of(context).bodyTypeTruck,
    S.of(context).bodyTypeSuperSport,
  ];
  final MyLocationProvider myLocationProvider = MyLocationProvider();
  late final GetProfileCubit _getProfileCubit;

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _getProfileCubit = GetProfileCubit()..getProfile(uId!);
  }

  @override
  void dispose() {
    _getProfileCubit.close();
    super.dispose();
  }

  void getUserLocation(BuildContext context) async {
    final locationData = await myLocationProvider.getLocation();
    RegisterSubsCubits.get(context).latitude = locationData!.latitude;
    RegisterSubsCubits.get(context).longitude = locationData.longitude;
    setState(() {});
    Constants.showToast(msg: S.of(context).locationSavedSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide > 600;
    final bool isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    return RefreshIndicator(
      onRefresh: () => _getProfileCubit.getProfile(uId!),
      child: BlocProvider.value(
        value: _getProfileCubit,
        child: BlocConsumer<GetProfileCubit, GetProfileState>(
          listener: (context, state) {
            if (state is GetProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).tryAgainLater)),
              );
            }
          },
          builder: (context, state) {
            if (state is GetProfileLoading) {
              return const Center(child: CupertinoActivityIndicator());
            }

            if (state is GetProfileLoaded) {
              final profile = state.profile;

              return Container(
                // color: ColorsManager.sofltGoldGrey(context),
                color: Theme.of(context).scaffoldBackgroundColor,

                child: Column(
                  children: [
                    // ── Cover image ─────────────────────────────────
                    ClipRRect(
                      child: CachedNetworkImage(
                        imageUrl:
                            "${ApiConstants.imageApi}${profile.imageCover}",
                        height: isTablet ? (isPortrait ? 200.h : 250.h) : 150.h,
                        width: double.infinity,
                        fit: BoxFit.fill,
                        placeholder: (_, __) => Container(
                          height: isTablet
                              ? (isPortrait ? 200.h : 250.h)
                              : 150.h,
                          color: ColorsManager.sofltGoldGrey(context),
                        ),
                        errorWidget: (_, __, ___) => const Icon(Icons.error),
                      ),
                    ),

                    verticalSpace(5),

                    // ── Avatar + name row ────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Avatar with gold ring
                          Container(
                            decoration: BoxDecoration(
                              // shape: BoxShape.circle,
                              // gradient: _gradient,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: ReusableBorderedImage(
                              imageUrl:
                                  "${ApiConstants.imageApi}${profile.imageLogo}",
                              size: 35,
                            ),
                          ),
                          horizontalSpace(8),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Name + verification
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      Text(
                                        '${profile.firstName} ${profile.lastName ?? ""}'
                                            .trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyles.gfontsectionname(
                                          context,
                                        ),
                                      ),
                                      if (widget.isIsVerified == true)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.w,
                                          ),
                                          child: Image.asset(
                                            'assets/images/T.png',
                                            height: 16.h,
                                            width: 16.w,
                                          ),
                                        )
                                      else
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 6.w,
                                          ),
                                          child: Text(
                                            '|',
                                            style: TextStyles.font13BlackBold(
                                              context,
                                            ),
                                          ),
                                        ),
                                      Text(
                                        '${profile.firstNameArabic} ${profile.lastNameArabic ?? ""}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyles.gfontsectionname(
                                          context,
                                        ).copyWith(fontWeight: FontWeight.w900),
                                      ),
                                      // ✅ Trusted Seller badge
                                      if (profile.isVerifiedSeller == true) ...[
                                        SizedBox(width: 4.h),
                                        TrustedSellerBadge(
                                          isVerifiedSeller: true,
                                        ),
                                        SizedBox(height: 2.h),
                                      ],
                                    ],
                                  ),
                                ),

                                // Location info
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () => getUserLocation(context),
                                        child: Icon(
                                          Icons.location_on,
                                          size: 12.w,
                                          color: const Color(0xFFB49076),
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Builder(
                                        builder: (context) {
                                          final subscriberTypeDisplay =
                                              displaySubscriberType(
                                                profile.subscriberType,
                                              );
                                          final text = widget.isrent!
                                              ? "${profile.city} | $subscriberTypeDisplay | ${profile.businessCity} | ${profile.businessZone}"
                                              : "${profile.city} | $subscriberTypeDisplay | ${profile.businessCity} | ${profile.businessZone} | ${profile.businessGate} | ${profile.businessActivity} | ${profile.otherBusinessActivity}";
                                          return Text(
                                            text,
                                            style:
                                                MediaQuery.of(
                                                      context,
                                                    ).size.width <=
                                                    360
                                                ? TextStyles.osecondary8Text(
                                                    context,
                                                  )
                                                : TextStyles.osecondary9Text(
                                                    context,
                                                  ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    verticalSpace(6),

                    // ── Following / Followers / Friends row ──────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStatChip(
                            context,
                            label: S.of(context).following,
                            value: '${profile.followedCount}',
                          ),
                          _buildStatDivider(),
                          _buildStatChip(
                            context,
                            label: S.of(context).followers,
                            value: '${profile.followerCount}',
                          ),
                          _buildStatDivider(),
                          _buildStatChip(
                            context,
                            label: S.of(context).friends,
                            value: '${profile.followerCount}',
                          ),
                        ],
                      ),
                    ),

                    verticalSpace(4),

                    // ── Motor World carousel ─────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 5.w,
                        vertical: 1.h,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFD2B095,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: const Color(
                              0xFFD2B095,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: CarouselSlider.builder(
                          itemCount: _groups(context).length,
                          itemBuilder: (context, index, realIndex) {
                            return Text(
                              _groups(context)[index],
                              style: TextStyles.osecondary9Text(context)
                                  .copyWith(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet
                                        ? 11
                                        : null, // 👈 ثابت على التابلت بس
                                  ),
                            );
                          },

                          // options: CarouselOptions(
                          //   height: isTablet
                          //       ? (isPortrait ? 22 : 26)
                          //       : 15, // 👈 قللت الأرقام القديمة (40/60)
                          //   autoPlay: true,
                          //   autoPlayInterval: const Duration(seconds: 3),
                          //   autoPlayAnimationDuration: const Duration(
                          //     milliseconds: 500,
                          //   ),
                          //   autoPlayCurve: Curves.easeInCubic,
                          //   viewportFraction: 0.20,
                          // ),
                          options: CarouselOptions(
                            height: isTablet ? (isPortrait ? 22 : 26) : 15,
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 3),
                            autoPlayAnimationDuration: const Duration(
                              milliseconds: 500,
                            ),
                            autoPlayCurve: Curves.easeInCubic,
                            viewportFraction: 0.20,
                            enableInfiniteScroll: false,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Center(
              child: Text('No Data', style: TextStyles.font13GreyBold(context)),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyles.pfontsectionfuel(
                  context,
                ).copyWith(fontSize: 10.sp),
              ),
              horizontalSpace(4.w),
              Text(
                value,
                style: TextStyles.numbers(context).copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 24,
      width: 1,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}
