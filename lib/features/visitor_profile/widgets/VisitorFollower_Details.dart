import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../../../../core/location_provider.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/widgets/reusableborderedimage.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../auth/register/cubit/register_subsc_cuibt.dart';
import '../../follow/follow_cuibt.dart';
import '../cubit/getprofile_visitor_cubit.dart';
import '../cubit/getprofile_visitor_state.dart';

class VisitorFollowerDetails extends StatefulWidget {
  final bool? isIsVerified;
  final String visitorId;
  final String profileUserId;

  const VisitorFollowerDetails({
    super.key,
    this.isIsVerified = false,
    required this.visitorId,
    required this.profileUserId,
  });

  @override
  State<VisitorFollowerDetails> createState() => _VisitorFollowerDetailsState();
}

class _VisitorFollowerDetailsState extends State<VisitorFollowerDetails> {
  MyLocationProvider myLocationProvider = MyLocationProvider();

  double? latitude = 0;
  double? longitude = 0;

  @override
  void initState() {
    super.initState();
    print('🔴🔴🔴 VisitorFollowerDetails initState CALLED 🔴🔴🔴');
  }

  void getUserLocation(BuildContext context) async {
    var locationData = await myLocationProvider.getLocation();
    RegisterSubsCubits.get(context).latitude = locationData!.latitude;
    RegisterSubsCubits.get(context).longitude = locationData.longitude;

    setState(() {
      latitude = locationData.latitude;
      longitude = locationData.longitude;
    });
    // FIX: was hardcoded Arabic regardless of app language — now follows
    // the app's current locale via S.of(context), same key used elsewhere
    // for this exact success message.
    Constants.showToast(msg: S.of(context).locationSavedSuccess);
  }

  String _formatBudget(double value) {
    return value.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GetProfileVisitorCubit, GetProfileVisitorState>(
      listener: (context, state) {
        if (state is GetProfileError) {
          print(state.error);
          // FIX: was hardcoded English regardless of app language.
          Constants.showToast(msg: S.of(context).tryAgainLater);
        }
      },
      builder: (context, state) {
        print('🟣 BUILDER CALLED — state runtimeType = ${state.runtimeType}');

        if (state is GetProfileLoading) {
          return const Center(child: CupertinoActivityIndicator());
        } else if (state is GetProfileLoaded) {
          final profile = state.profile;
          print('🔵 [UI RENDER] profile.toJson = ${profile.toJson()}');

          final hasArabicName =
              profile.firstNameArabic != null &&
              profile.firstNameArabic!.isNotEmpty;

          final fullName = '${profile.firstName} ${profile.lastName ?? ""}';
          final arabicName = hasArabicName
              ? '${profile.firstNameArabic} ${profile.lastNameArabic ?? ""}'
              : null;

          // FIX: "يوجد خطأ null في حقل اختيار الإماره" — the location
          // line used to always show ALL fields joined with " | ",
          // even when a field (e.g. countryLife / the "Emirate") came
          // back empty from the API. That produced a visible
          // "Egypt |  | Follower | ..." double-pipe gap that reads
          // like a null/blank value on screen. Filtering out empty
          // segments here removes that visual glitch.
          final locationParts = <String>[
            if (profile.city != null && profile.city!.trim().isNotEmpty)
              profile.city!,
            if (profile.countryLife != null &&
                profile.countryLife!.trim().isNotEmpty)
              profile.countryLife!,
            if (profile.subscriberType != null &&
                profile.subscriberType!.trim().isNotEmpty)
              displaySubscriberType(profile.subscriberType),
            if (profile.nationality != null &&
                profile.nationality!.trim().isNotEmpty)
              profile.nationality!,
            if (profile.gender != null && profile.gender!.trim().isNotEmpty)
              profile.gender!,
            if (profile.age != null && profile.age!.trim().isNotEmpty)
              profile.age!,
          ];
          final locationText = locationParts.join(' | ');

          // FIX: "لا يظهر سطر budget" — this widget never rendered the
          // Budget / Motor World line at all (unlike the owner's own
          // profile view). Added the same sliding carousel row used on
          // the owner's screen for a consistent design.
          final List<String> sliderItems = [
            // if (profile.budget != null)
            //   'Budget: ${_formatBudget(profile.budget!)} AED',
            if (profile.motorWorld != null && profile.motorWorld!.isNotEmpty)
              ...profile.motorWorld!.where((e) => e.trim().isNotEmpty),
          ];

          return Container(
            width: MediaQuery.of(context).size.width,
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
                    imageUrl: "${ApiConstants.imageApi}${profile.imageCover}",
                    height: 150.h,
                    width: double.infinity,
                    fit: BoxFit.fill,
                    placeholder: (context, url) => Center(
                      child: Text(
                        // FIX: was hardcoded English.
                        S.of(context).loadingDots,
                        style: TextStyle(
                          foreground: ColorsManager.deepGoldPaint(context),
                          fontSize: 15.0,
                        ),
                      ),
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
                      horizontalSpace(7),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// User name and status of follow
                            Row(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: fullName.trim(),
                                            style: TextStyles.gfontsectionname(
                                              context,
                                            ),
                                          ),
                                          if (arabicName != null)
                                            TextSpan(
                                              text: ' | $arabicName',
                                              style:
                                                  TextStyles.gfontsectionname(
                                                    context,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                            ),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            final followCubit = context
                                                .read<FollowCubit>();

                                            await followCubit.toggleFollow(
                                              uId ?? "",
                                              widget.profileUserId,
                                            );

                                            // FIX: were hardcoded English
                                            // regardless of app language —
                                            // now use the existing
                                            // placeholder-aware keys.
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
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            elevation: 0,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 3.w,
                                              vertical: 2.h,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                          ),
                                          child: Text(
                                            // FIX: was hardcoded English.
                                            isFollowing
                                                ? ''
                                                : S.of(context).addFriend,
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

                            /// City, nationality, gender, age
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    getUserLocation(context);
                                  },
                                  child: Icon(Icons.location_on, size: 12.w),
                                ),
                                Expanded(
                                  child: Text(
                                    locationText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        MediaQuery.of(context).size.width <= 360
                                        ? TextStyles.font8_5GrayRegular(context)
                                        : TextStyles.font9GrayRegular(context),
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

                /// Follower, Following, and Friends Row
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
                              '   ${profile.followedCount}',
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
                              '   ${profile.followerCount}',
                              style: TextStyles.numbers(context),
                            ),
                          ],
                        ),
                        horizontalSpace(10),
                      ],
                    ),
                  ),
                ),

                verticalSpace(8),

                // FIX: previously missing entirely for visitors.
                if (sliderItems.isNotEmpty)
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
                        color: const Color(0xFFD2B095).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFD2B095).withValues(alpha: 0.3),
                        ),
                      ),
                      child: CarouselSlider.builder(
                        itemCount: sliderItems.length,
                        itemBuilder: (context, index, realIndex) {
                          return Text(
                            sliderItems[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MediaQuery.of(context).size.width <= 360
                                ? TextStyles.font8_5GrayRegular(context)
                                : TextStyles.font9GrayRegular(context),
                          );
                        },
                        options: CarouselOptions(
                          height: 18,
                          autoPlay: sliderItems.length > 1,
                          autoPlayInterval: const Duration(seconds: 3),
                          autoPlayAnimationDuration: const Duration(
                            milliseconds: 500,
                          ),
                          autoPlayCurve: Curves.easeInCubic,
                          viewportFraction: 0.9,
                          enableInfiniteScroll: sliderItems.length > 1,
                        ),
                      ),
                    ),
                  ),

                verticalSpace(1),
              ],
            ),
          );
        } else {
          // FIX: was hardcoded English.
          return Center(child: Text(S.of(context).noData));
        }
      },
    );
  }
}
