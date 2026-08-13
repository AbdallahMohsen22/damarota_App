import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/location_provider.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/reusableborderedimage.dart';
import '../../../core/widgets/trusted_seller_badge.dart';
import '../../auth/register/cubit/register_subsc_cuibt.dart';
import '../../follow/follow_cuibt.dart';
import '../cubit/getprofile_visitor_cubit.dart';
import '../cubit/getprofile_visitor_state.dart';

class VisitorProfileDetailss extends StatefulWidget {
  final bool? isIsVerified;
  final String visitorId;
  final String profileUserId;
  final bool? isrent;

  const VisitorProfileDetailss({
    super.key,
    this.isIsVerified = false,
    required this.visitorId,
    required this.profileUserId,
    this.isrent = false,
  });

  @override
  State<VisitorProfileDetailss> createState() => _VisitorProfileDetailssState();
}

class _VisitorProfileDetailssState extends State<VisitorProfileDetailss> {
  MyLocationProvider myLocationProvider = MyLocationProvider();

  double? latitude = 0;
  double? longitude = 0;

  void getUserLocation(BuildContext context) async {
    var locationData = await myLocationProvider.getLocation();
    RegisterSubsCubits.get(context).latitude = locationData!.latitude;
    RegisterSubsCubits.get(context).longitude = locationData.longitude;

    setState(() {
      latitude = locationData.latitude;
      longitude = locationData.longitude;
    });
    // FIX: was hardcoded Arabic regardless of app language.
    Constants.showToast(msg: S.of(context).locationSavedSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<GetProfileVisitorCubit>().getProfile(
        profileUserId: widget.profileUserId,
        visitorId: widget.visitorId,
      ),
      child: BlocProvider(
        create: (context) => GetProfileVisitorCubit()
          ..getProfile(
            profileUserId: widget.profileUserId,
            visitorId: widget.visitorId,
          ),
        child: BlocConsumer<GetProfileVisitorCubit, GetProfileVisitorState>(
          listener: (context, state) {
            if (state is GetProfileError) {
              print(state.error);
              // FIX: was hardcoded English regardless of app language.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).tryAgainLater)),
              );
            }
          },
          builder: (context, state) {
            if (state is GetProfileLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is GetProfileLoaded) {
              final profile = state.profile;

              final hasArabicName =
                  profile.firstNameArabic != null &&
                  profile.firstNameArabic!.isNotEmpty;

              final fullName = '${profile.firstName} ${profile.lastName ?? ""}';
              final arabicName = hasArabicName
                  ? '${profile.firstNameArabic} ${profile.lastNameArabic ?? ""}'
                  : null;

              // 1) فلترة الـ location parts — تجاهل قيمة "Follower" الـ placeholder
              final locationParts = <String>[
                if (profile.city != null && profile.city!.trim().isNotEmpty)
                  profile.city!,
                if (profile.subscriberType != null &&
                    profile.subscriberType!.trim().isNotEmpty &&
                    profile.subscriberType != "Follower")
                  displaySubscriberType(profile.subscriberType),
                if (profile.businessCity != null &&
                    profile.businessCity!.trim().isNotEmpty &&
                    profile.businessCity != "Follower")
                  profile.businessCity!,
                if (profile.businessZone != null &&
                    profile.businessZone!.trim().isNotEmpty &&
                    profile.businessZone != "Follower")
                  profile.businessZone!,
                if (widget.isrent != true) ...[
                  if (profile.businessGate != null &&
                      profile.businessGate!.trim().isNotEmpty &&
                      profile.businessGate != "Follower")
                    profile.businessGate!,
                  if (profile.businessActivity != null &&
                      profile.businessActivity!.trim().isNotEmpty &&
                      profile.businessActivity != "Follower")
                    profile.businessActivity!,
                  if (profile.otherBusinessActivity != null &&
                      profile.otherBusinessActivity!.trim().isNotEmpty &&
                      profile.otherBusinessActivity != "Follower")
                    profile.otherBusinessActivity!,
                ],
              ];
              final locationText = locationParts.join(' | ');

              // 2) استخدام motorWorld بدل motorGate في الكاروسيل
              final List<String> carouselItems = (profile.motorWorld ?? [])
                  .where((e) => e.trim().isNotEmpty)
                  .toList();
              return Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(0),
                    topRight: Radius.circular(0),
                  ),
                  color: ColorsManager.sofltGoldGrey(context),
                ),
                child: Column(
                  children: [
                    ///cover image
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(0),
                        topRight: Radius.circular(0),
                        bottomRight: Radius.circular(0),
                        bottomLeft: Radius.circular(0),
                      ),
                      child: CachedNetworkImage(
                        imageUrl:
                            "${ApiConstants.imageApi}${profile.imageCover}",
                        height: 150.h,
                        width: double.infinity,
                        fit: BoxFit.fill,
                        placeholder: (context, url) => Container(
                          height: 150.h,
                          color: ColorsManager.sofltGoldGrey(context),
                        ),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),

                    verticalSpace(5),

                    ///details info user
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(2),
                            child: ReusableBorderedImage(
                              imageUrl:
                                  "${ApiConstants.imageApi}${profile.imageLogo}",
                              size: 35,
                            ),
                          ),
                          horizontalSpace(7),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// Name + verification + Follow button
                                Row(
                                  children: [
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            Text(
                                              fullName.trim(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  TextStyles.gfontsectionname(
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
                                            else if (arabicName != null)
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 6.w,
                                                ),
                                                child: Text(
                                                  '|',
                                                  style:
                                                      TextStyles.font13BlackBold(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                            if (arabicName != null)
                                              Text(
                                                arabicName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    TextStyles.gfontsectionname(
                                                      context,
                                                    ).copyWith(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                              ),
                                            if (profile.isVerifiedSeller ==
                                                true) ...[
                                              SizedBox(width: 4.w),
                                              const TrustedSellerBadge(
                                                isVerifiedSeller: true,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 5.w,
                                      ),
                                      child: BlocBuilder<FollowCubit, Map<String, FollowState>>(
                                        builder: (context, state) {
                                          final followState =
                                              state[widget.profileUserId];

                                          if (followState == null) {
                                            return const SizedBox();
                                          }

                                          final isFollowing =
                                              followState.isFollowing;

                                          return Container(
                                            decoration: BoxDecoration(
                                              gradient: isFollowing
                                                  ? null
                                                  : GradientsManager.mainGoldGradient(
                                                      context,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: ElevatedButton(
                                              onPressed: () async {
                                                final followCubit = context
                                                    .read<FollowCubit>();

                                                await followCubit.toggleFollow(
                                                  uId ?? "",
                                                  widget.profileUserId,
                                                );

                                                // FIX: were hardcoded
                                                // English regardless of
                                                // app language.
                                                Constants.showToast(
                                                  msg: isFollowing
                                                      ? S
                                                            .of(context)
                                                            .youHaveUnfollowedUser(
                                                              profile.userName ??
                                                                  '',
                                                            )
                                                      : S
                                                            .of(context)
                                                            .youAreNowFollowingUser(
                                                              profile.userName ??
                                                                  '',
                                                            ),
                                                  duration: const Duration(
                                                    seconds: 1,
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.transparent,
                                                shadowColor: Colors.transparent,
                                                elevation: 0,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 3.w,
                                                  vertical: 2.h,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                              ),
                                              child: Text(
                                                // FIX: was hardcoded
                                                // English.
                                                isFollowing
                                                    ? ''
                                                    : S.of(context).follow,
                                                style: TextStyle(
                                                  fontSize: 9.sp,
                                                  fontWeight: FontWeight.w600,
                                                  fontFamily:
                                                      TextStyles.fontFollowbutton(
                                                        context,
                                                      ).fontFamily,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                verticalSpace(1),

                                /// City / business location info
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        getUserLocation(context);
                                      },
                                      child: Icon(
                                        Icons.location_on,
                                        size: 12.w,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        locationText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            MediaQuery.of(context).size.width <=
                                                360
                                            ? TextStyles.osecondary8Text(
                                                context,
                                              )
                                            : TextStyles.osecondary9Text(
                                                context,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    verticalSpace(6),

                    /// Following / Follower / Friends row
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 70.h),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  // FIX: was hardcoded English.
                                  S.of(context).followingTab,
                                  style: TextStyles.pfontsectionfuel(context),
                                ),
                                Text(
                                  '  ${profile.followedCount}',
                                  style: TextStyles.numbers(context),
                                ),
                              ],
                            ),
                            horizontalSpace(10),
                            Row(
                              children: [
                                Text(
                                  // FIX: was hardcoded English. New key
                                  // "followerCountLabel" added since the
                                  // singular "Follower" (distinct from
                                  // the "Followers" tab label) had no
                                  // existing match.
                                  S.of(context).followerCountLabel,
                                  style: TextStyles.pfontsectionfuel(context),
                                ),
                                Text(
                                  '  ${profile.followerCount}',
                                  style: TextStyles.numbers(context),
                                ),
                              ],
                            ),
                            horizontalSpace(10),
                            Row(
                              children: [
                                Text(
                                  // FIX: was hardcoded English.
                                  S.of(context).friendsTab,
                                  style: TextStyles.pfontsectionfuel(context),
                                ),
                                Text(
                                  '  ${profile.followerCount}',
                                  style: TextStyles.numbers(context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    verticalSpace(8),

                    // FIX: real vehicle-category data instead of the old
                    // hardcoded fake list; hidden entirely when the seller
                    // has none set, instead of always showing filler text.
                    if (carouselItems.isNotEmpty)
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
                            itemCount: carouselItems.length,
                            itemBuilder: (context, index, realIndex) {
                              return Text(
                                carouselItems[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyles.osecondary9Text(context)
                                    .copyWith(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                              );
                            },
                            options: CarouselOptions(
                              height: 18,
                              autoPlay: carouselItems.length > 1,
                              autoPlayInterval: const Duration(seconds: 3),
                              autoPlayAnimationDuration: const Duration(
                                milliseconds: 500,
                              ),
                              autoPlayCurve: Curves.easeInCubic,
                              viewportFraction: 0.35,
                              enableInfiniteScroll: carouselItems.length > 1,
                            ),
                          ),
                        ),
                      ),

                    verticalSpace(1),
                  ],
                ),
              );
            } else {
              return Center(
                child: Text(
                  // FIX: was hardcoded English.
                  S.of(context).noData,
                  style: TextStyles.font13GreyBold(context),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
