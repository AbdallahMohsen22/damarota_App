// ignore_for_file: must_be_immutable
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/dimensions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/routing/routes.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/widgets/reusableborderedimage.dart';
import '../../../core/widgets/trusted_seller_badge.dart';
import '../../../generated/l10n.dart';
import '../../follow/follow_cuibt.dart';
import 'alerts/parent_alert.dart';
import 'package:url_launcher/url_launcher.dart';

class PostHeader extends StatelessWidget {
  const PostHeader({
    this.post,
    this.isProfile = false,
    super.key,
    this.isTurbo = false,
    this.showOnlyDots = false,
    this.issold = false,
    this.isvisitor = false,
    this.isBack = false,
    this.repaintKey,
  });
  final Post? post;
  final bool isProfile;
  final bool isTurbo;
  final bool showOnlyDots;
  final bool issold;
  final bool? isvisitor;
  final bool isBack;
  final GlobalKey? repaintKey;

  String _displaySubscriberType(String? value) {
    if (value == null) return '';
    final cleaned = value
        .replaceAll(RegExp(r'\s*\((?:free|Free)\)\s*'), '')
        .trim();
    return cleaned == 'Dealer' ? 'Freelancer' : cleaned;
  }

  @override
  Widget build(BuildContext context) {
    var postModel = post!.post!;
    String? userOfType = post!.user!.usersType;
    final isRent = post!.post!.isRent!;
    final user = post!.user!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isvisitor == true) {
      return parentAlertForPost(
        isFeatured: postModel.feature!,
        context: context,
        postId: postModel.id!,
        postModel: post!,
        repaintKey: repaintKey,
      );
    }
    if (isProfile || isTurbo) {
      if (isTurbo || post!.post!.sold == true) {
        return Container();
      }

      return showOnlyDots
          ? parentAlert(
              isFeatured: post!.post!.feature!,
              context: context,
              postId: post!.post!.id!,
              postModel: post!,
              isProfile: isProfile,
              issold: issold,
              repaintKey: repaintKey,
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                parentAlert(
                  isFeatured: post!.post!.feature!,
                  context: context,
                  postId: post!.post!.id!,
                  postModel: post!,
                  isProfile: isProfile,
                  issold: issold,
                  repaintKey: repaintKey,
                ),
              ],
            );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (isBack)
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  Icons.arrow_back_ios_outlined,
                  size: 25.w,
                  color: Theme.of(context).iconTheme.color,
                ),
              ),
            GestureDetector(
              onTap: () {
                if (uId != post?.user?.id) {
                  Navigator.pushNamed(
                    context,
                    Routes.visitedProfileScreen,
                    arguments: {
                      'visitorId': uId!,
                      'profileUserId': post!.user!.id,
                      'profileusername': post!.user!.userName,
                    },
                  );
                } else {
                  Constants.showToast(
                    msg: S.of(context).manageProfileFromSettings,
                  );
                }
              },
              child: ReusableBorderedImage(
                imageUrl: '${ApiConstants.imageApi}${post?.user!.imageLogo}',
                size: Dimensions.isTablet(context) ? 20.sp : 35,
              ),
            ),
            SizedBox(width: 5.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (uId != post?.user?.id) {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.visitedProfileScreen,
                                        arguments: {
                                          'visitorId': uId!,
                                          'profileUserId': post!.user!.id,
                                          'profileusername':
                                              post!.user!.userName,
                                        },
                                      );
                                    } else {
                                      Constants.showToast(
                                        msg: S
                                            .of(context)
                                            .manageProfileFromSettings,
                                      );
                                    }
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      post?.user?.firstName
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true
                                          ? Text(
                                              '${post!.user!.firstName!} ${post!.user!.lastName ?? ""}'
                                                  .trim(),
                                              style:
                                                  TextStyles.gfontsectionname(
                                                    context,
                                                  ),
                                            )
                                          : const SizedBox.shrink(),
                                      SizedBox(width: 1.w),
                                      if (post?.user?.isVerified == true)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 0.w,
                                          ),
                                          child: GestureDetector(
                                            onTap: () {
                                              if (uId != post?.user?.id) {
                                                Navigator.pushNamed(
                                                  context,
                                                  Routes.visitedProfileScreen,
                                                  arguments: {
                                                    'visitorId': uId!,
                                                    'profileUserId':
                                                        post!.user!.id,
                                                    'profileusername':
                                                        post!.user!.userName,
                                                  },
                                                );
                                              } else {
                                                Constants.showToast(
                                                  msg: S
                                                      .of(context)
                                                      .manageProfileFromSettings,
                                                );
                                              }
                                            },
                                            child: Image.asset(
                                              'assets/images/T.png',
                                              height: 16.h,
                                              width: 16.w,
                                            ),
                                          ),
                                        )
                                      else
                                        Text(
                                          ' | ',
                                          style: TextStyles.font13BlackBold(
                                            context,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 1.w),
                                GestureDetector(
                                  onTap: () {
                                    if (uId != post?.user?.id) {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.visitedProfileScreen,
                                        arguments: {
                                          'visitorId': uId!,
                                          'profileUserId': post?.user?.id,
                                          'profileusername':
                                              post?.user?.userName,
                                        },
                                      );
                                    } else {
                                      Constants.showToast(
                                        msg: S
                                            .of(context)
                                            .manageProfileFromSettings,
                                      );
                                    }
                                  },
                                  child:
                                      post?.user?.firstNameArabic
                                              ?.trim()
                                              .isNotEmpty ==
                                          true
                                      ? Text(
                                          '${post!.user!.firstNameArabic!} ${post!.user!.lastNameArabic ?? ""}',
                                          style:
                                              TextStyles.gfontsectionname(
                                                context,
                                              ).copyWith(
                                                fontWeight: FontWeight.w900,
                                              ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      if (uId != post?.user?.id)
                        BlocBuilder<FollowCubit, Map<String, FollowState>>(
                          builder: (context, state) {
                            final followState = state[post!.user!.id!];

                            if (followState == null) {
                              return const SizedBox();
                            }

                            final isFollowing = followState.isFollowing;

                            return TextButton(
                              onPressed: () async {
                                final followCubit = context.read<FollowCubit>();
                                final username = post!.user!.userName ?? '';

                                await followCubit.toggleFollow(
                                  uId ?? "",
                                  post!.user!.id!,
                                );

                                Constants.showToast(
                                  msg: isFollowing
                                      ? S
                                            .of(context)
                                            .youHaveUnfollowed(username)
                                      : S
                                            .of(context)
                                            .youAreNowFollowing(username),
                                  duration: const Duration(seconds: 1),
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              // ✅ FIX: بدل ما كانت Text واحدة، دلوقتي Row فيها
                              // "+" بلون الـ Gold المعتمد في التطبيق (deepGoldPaint)
                              // وكلمة "Follow" بلون أسود في اللايت مود وأبيض في
                              // الدارك مود. تظهر بس لما اليوزر لسه مش فولو (نفس
                              // السلوك القديم اللي كان بيخفي الكلام لو isFollowing).
                              child: isFollowing
                                  ? const SizedBox.shrink()
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '+ ',
                                          style:
                                              TextStyles.fontFollowbutton(
                                                context,
                                              ).copyWith(
                                                foreground:
                                                    ColorsManager.deepGoldPaint(
                                                      context,
                                                    ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        Text(
                                          S.of(context).follow,
                                          style:
                                              TextStyles.fontFollow1button(
                                                context,
                                              ).copyWith(
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black,
                                              ),
                                        ),
                                      ],
                                    ),
                            );
                          },
                        ),
                      horizontalSpace(5),
                      parentAlertForPost(
                        isFeatured: postModel.feature ?? false,
                        context: context,
                        postId: postModel.id ?? 0,
                        postModel: post!,
                        repaintKey: repaintKey,
                      ),
                    ],
                  ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          _showLocationDialog(context);
                        },
                        child: Icon(Icons.location_on, size: 12.w),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final subscriberType = _displaySubscriberType(
                              user.subscriberType,
                            );
                            final text = "${user.city} | $subscriberType";
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 2.h),
                                Text(
                                  text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      MediaQuery.of(context).size.width <= 360
                                      ? TextStyles.osecondary8Text(
                                          context,
                                        ).copyWith(fontSize: 6.sp)
                                      : TextStyles.osecondary9Text(
                                          context,
                                        ).copyWith(fontSize: 7.sp),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      if (post?.user?.isVerifiedSeller == true) ...[
                        TrustedSellerBadge(isVerifiedSeller: true),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showLocationDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  S.of(context).locationMaps,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 16),
                Image.asset(
                  'assets/images/location.png',
                  width: 50.w,
                  height: 50.h,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    launchCustomUrl(
                      context,
                      "https://www.google.com/maps/search/?api=1&query=${post!.user!.latitude},${post!.user!.longitude}",
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsManager.deepGold(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 80.w),
                    child: Text(
                      S.of(context).go,
                      style: TextStyles.font13WhiteBold(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
