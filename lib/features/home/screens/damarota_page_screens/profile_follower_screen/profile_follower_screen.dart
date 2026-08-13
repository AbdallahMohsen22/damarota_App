import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/profile_follower_details_with_cover_image.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../core/helpers/spacing.dart';
import '../../../../../core/routing/routes.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/theming/colors.dart';
import '../../../../../core/theming/gradientscolor.dart';
import '../../../../../core/theming/styles.dart';
import '../../../../../core/widgets/damarota_logo.dart';
import '../../../../myFollowers/myFriends_screen.dart';
import '../../../../my_beep/cuibt/mention_cuibt.dart';
import '../../../../my_beep/cuibt/mention_state.dart';
import '../../../../my_beep/my_beep_screen.dart';
import '../../../../myfollowing/myfollowing_screen.dart';

import '../../../../saved_posts/saved_posts_screen.dart';
import '../../../../share/share_dialog.dart';
import '../../../widgets/user_notification.dart';
import '../profile_subscriber_screen/User_Statistics/StatisticsScreen.dart';
import 'get_profile_data/get_profile_cuibt.dart';
import 'get_profile_data/get_profile_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class ProfileFollowerScreen extends StatefulWidget {
  const ProfileFollowerScreen({Key? key}) : super(key: key);

  @override
  State<ProfileFollowerScreen> createState() => _ProfileFollowerScreenState();
}

class _ProfileFollowerScreenState extends State<ProfileFollowerScreen>
    with TickerProviderStateMixin {
  late TabController _profileTabcontroller;

  @override
  void initState() {
    super.initState();
    _profileTabcontroller = TabController(vsync: this, length: 5);
  }

  @override
  void dispose() {
    _profileTabcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetProfileCubit()..getProfile(uId!),
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: InkWell(
              onTap: () {
                context.pushReplacementNamed(Routes.homeScreen);
                //Navigator.of(context).pop();
              },
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Theme.of(context).textTheme.bodyLarge!.color,
              ),
            ),
            centerTitle: false,
            titleSpacing: -5.w,
            automaticallyImplyLeading: false,
            leadingWidth: 30.w,
            title: const DamarotaAppBarLogo(),
            actions: [
              Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () {
                            // context.pushNamed(Routes.notificationScreen);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return const UserNotification(
                                    isProfile: true,
                                  );
                                },
                              ),
                            );
                          },
                          child: Image.asset(
                            'assets/images/notificationspp.png',
                            height: 21,
                            width: 21,
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                        ),
                        horizontalSpace(5),
                        // InkWell(
                        // onTap: () {
                        //   context.pushNamed(
                        //     Routes.updateProfileFollowerScreen,
                        //   );
                        // },
                        //   child: Image.asset(
                        //     'assets/images/edite.png',
                        //     height: 25,
                        //     width: 25,
                        //     color: Theme.of(context).textTheme.bodyLarge!.color,
                        //   ),
                        // ),
                        _buildIconWithLabel(
                          context,
                          onTap: () {
                            context.pushNamed(
                              Routes.updateProfileFollowerScreen,
                            );
                          },
                          imagePath: 'assets/images/edite0.png',
                        ),

                        horizontalSpace(5),

                        InkWell(
                          onTap: () {
                            Share.share(S.of(context).heyPleaseVisitMyProfile);
                          },
                          child: Image.asset(
                            'assets/images/share_new.png',
                            height: 23,
                            width: 23,
                            color: Theme.of(context).textTheme.bodyLarge!.color!
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        horizontalSpace(15),
                      ],
                    ),
                  ),
                  // Expanded(
                  //   child: Row(
                  //     children: [
                  //       const Text("Call"),
                  //       horizontalSpace(15),
                  //       const Text("Send"),
                  //     ],
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
          body: BlocConsumer<GetProfileCubit, GetProfileState>(
            listener: (context, state) {},
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) {
              if (state is GetProfileLoaded) {
                final profile = state.profile;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: Column(
                    children: [
                      const ProfileFollowerDetailsWithCoverImage(),
                      Container(
                        height: 35.h,
                        child: TabBar(
                          controller: _profileTabcontroller,
                          tabAlignment: TabAlignment.start,
                          //labelColor: Colors.white,
                          indicatorWeight: 1.0,
                          indicator: BoxDecoration(
                            gradient: GradientsManager.mainGoldGradient(
                              context,
                            ),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          isScrollable: true,
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          indicatorColor: Theme.of(
                            context,
                          ).textTheme.bodyLarge!.color,
                          unselectedLabelColor: Theme.of(
                            context,
                          ).textTheme.bodyLarge!.color,
                          labelStyle: MediaQuery.of(context).size.width <= 360
                              ? TextStyles.font12WhiteBold(context)
                              : MediaQuery.of(context).size.width <= 390
                              ? TextStyles.font13WhiteBold(context)
                              : TextStyles.font14WhiteBold(context),
                          unselectedLabelStyle:
                              MediaQuery.of(context).size.width <= 360
                              ? TextStyles.font12BlackBold(context)
                              : MediaQuery.of(context).size.width <= 390
                              ? TextStyles.font13BlackBold(context)
                              : TextStyles.font14WhiteBold(context),
                          tabs: [
                            Tab(
                              child: Row(
                                children: [
                                  Text(
                                    S.of(context).save,
                                    // style: TextStyles.font10BlackBold.copyWith(
                                    //     fontSize: 15
                                    // ),
                                  ),
                                  // const SizedBox(width: 10),
                                  // Text(
                                  //   "${profile.countPostSave}",
                                  //   style: TextStyles.numbers(context),
                                  // ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                children: [
                                  Text(
                                    S.of(context).beep,
                                    // style: TextStyles.font10BlackBold.copyWith(
                                    //     fontSize: 15
                                    // ),
                                  ),
                                  // const SizedBox(width: 10),
                                  // BlocBuilder<MentionCubit, MentionState>(
                                  //   builder: (context, state) {
                                  //     final count = context
                                  //         .read<MentionCubit>()
                                  //         .unreadMentionsCount;
                                  //     return Text(
                                  //       count > 99 ? '99+' : '$count',
                                  //       style: TextStyles.numbers(
                                  //         context,
                                  //       ).copyWith(fontSize: 12),
                                  //     );
                                  //   },
                                  // ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                children: [
                                  Text(
                                    S.of(context).followingTab,
                                    // style: TextStyles.font10BlackBold
                                    //     .copyWith(fontSize: 15
                                    // ),
                                  ),
                                  // const SizedBox(width: 10),
                                  // Text(
                                  //   "${profile.followerCount}",
                                  //   style: TextStyles.numbers(
                                  //     context,
                                  //   ).copyWith(fontSize: 12),
                                  // ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                children: [
                                  Text(
                                    S.of(context).friendsTab,
                                    // style: TextStyles.font10BlackBold
                                    //     .copyWith(fontSize: 15),
                                  ),
                                  // const SizedBox(width: 10),
                                  // Text(
                                  //   "${profile.followedCount}",
                                  //   style: TextStyles.numbers(
                                  //     context,
                                  //   ).copyWith(fontSize: 12),
                                  // ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Text(
                                S.of(context).statisticsTab,
                                // style: TextStyles.font10BlackBold
                                //     .copyWith(fontSize: 15),
                              ),

                              // Row(
                              //   children: [
                              //
                              //     const SizedBox(
                              //       width: 10,
                              //     ),
                              //
                              //     Text(
                              //       "${profile.countLike}",
                              //       style: TextStyles.numbers(context)
                              //           .copyWith(fontSize: 12),
                              //     ),
                              //
                              //
                              //   ],
                              // ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _profileTabcontroller,
                          children: [
                            ///Save
                            // const Center(
                            //   child: SavedPostScreen(),
                            // ),
                            SavedPostScreen(
                              profileUserId: uId!,
                              onUnsaveCountChanged: () {
                                context
                                    .read<GetProfileCubit>()
                                    .updateSavedCountLocally(increment: false);
                              },
                            ),

                            // ///Beep
                            const Center(child: MyBeepScreen()),

                            //Following
                            Center(
                              child: MyFollowingScreen(profileUserId: uId!),
                            ),

                            ///Friends
                            Center(
                              child: MyFriendScreen(
                                profileUserId: uId!,
                                isvisitor: false,
                              ),
                            ),

                            StatisticsScreenPro(
                              profile: profile,
                              isfollower: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Center(child: Text(S.of(context).loadingDots));
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildIconWithLabel(
    BuildContext context, {
    required VoidCallback onTap,
    required String imagePath,
    String? label,
    double imageHeight = 23,
    double imageWidth = 23,
    double opacity = 1.0,
    bool isActive = false,
  }) {
    final Color iconColor = isActive
        ? ColorsManager.deepGold(context)
        : Theme.of(
            context,
          ).textTheme.bodyLarge!.color!.withValues(alpha: opacity);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Image.asset(
              imagePath,
              height: imageHeight,
              width: imageWidth,
              color: iconColor,
            ),
          ),
          label == null
              ? const SizedBox()
              : Text(
                  label,
                  style: TextStyles.font8BlackRegular(context).copyWith(
                    color: isActive
                        ? ColorsManager.deepGold(context)
                        : Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
        ],
      ),
    );
  }
}
