import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/location_provider.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../auth/register/cubit/register_subsc_cuibt.dart';
import 'get_profile_data/get_profile_cuibt.dart';
import 'get_profile_data/get_profile_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class ProfileFollowerDetailsWithCoverImage extends StatefulWidget {
  const ProfileFollowerDetailsWithCoverImage({super.key});

  @override
  State<ProfileFollowerDetailsWithCoverImage> createState() =>
      _ProfileFollowerDetailsWithCoverImageState();
}

class _ProfileFollowerDetailsWithCoverImageState
    extends State<ProfileFollowerDetailsWithCoverImage> {
  MyLocationProvider myLocationProvider = MyLocationProvider();

  double? latitude = 0;
  double? longitude = 0;

  void getUserLocation(context) async {
    var locationData = await myLocationProvider.getLocation();
    RegisterSubsCubits.get(context).latitude = locationData!.latitude;
    RegisterSubsCubits.get(context).longitude = locationData.longitude;

    setState(() {
      latitude = locationData.latitude;
      longitude = locationData.longitude;
    });
    Constants.showToast(msg: S.of(context).locationSavedSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetProfileCubit()..getProfile(uId!),
      child: BlocConsumer<GetProfileCubit, GetProfileState>(
        listener: (context, state) {
          if (state is GetProfileError) {
            print(state.error);
            Constants.showToast(msg: S.of(context).tryAgainLater);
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

            // Build the location line, dropping any empty/null segments so we
            // never render stray " |  | " gaps (e.g. countryLife coming back
            // as "" from the API).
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

            // Budget + Motor World are shown as a sliding row below the
            // Following/Friends row (matches the subscriber profile layout).
            final List<String> sliderItems = [
              if (profile.budget != null)
                '${S.of(context).budgetLabel}: ${_formatBudget(profile.budget!)} AED',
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
                          'Loading ...',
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
                      // FIX: aligning to the top (instead of a fixed-height
                      // SizedBox) keeps the avatar level with the name and
                      // location lines instead of drifting down, and removes
                      // the RenderFlex overflow previously caused by forcing
                      // 3 lines of text into a 37.h box.
                      // crossAxisAlignment: CrossAxisAlignment.start,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              /// User name and status of follow
                              SingleChildScrollView(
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
                                          MediaQuery.of(context).size.width <=
                                              360
                                          ? TextStyles.font8_5GrayRegular(
                                              context,
                                            )
                                          : TextStyles.font9GrayRegular(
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
                                'Following',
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
                                'Friends',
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

                  // FIX: explicit breathing room between the
                  // Following/Friends row and the Budget row (previously
                  // there was none — budget sat glued to the name block).
                  verticalSpace(8),

                  // FIX: Budget/Motor World is now a sliding carousel row,
                  // matching the subscriber profile's Motor World carousel,
                  // instead of a static, potentially-overflowing Text line.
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
            return const Center(child: Text('No Data'));
          }
        },
      ),
    );
  }

  String _formatBudget(double value) {
    return value.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}
