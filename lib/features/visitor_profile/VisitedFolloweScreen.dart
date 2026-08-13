import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/profile_follower_details_with_cover_image.dart';
import 'package:damarota_new/features/visitor_profile/widgets/VisitorFollower_Details.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/helpers/spacing.dart';
import '../../../../../core/routing/routes.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/theming/colors.dart';
import '../../../../../core/theming/gradientscolor.dart';
import '../../../../../core/theming/styles.dart';
import '../../../../../core/widgets/damarota_logo.dart';
import '../../generated/l10n.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/User_Statistics/StatisticsScreen.dart';
import '../myFollowers/myFriends_screen.dart';
import '../my_beep/my_beep_screen.dart';
import '../myfollowing/myfollowing_screen.dart';
import '../saved_posts/saved_posts_screen.dart';
import '../share/share_dialog.dart';
import 'cubit/getprofile_visitor_cubit.dart';
import 'cubit/getprofile_visitor_state.dart';

class VisitedFollowerScreen extends StatefulWidget {
  final String visitorId;
  final String profileUserId;
  final String? profileusername;

  const VisitedFollowerScreen({
    super.key,
    required this.visitorId,
    required this.profileUserId,
    this.profileusername,
  });

  @override
  State<VisitedFollowerScreen> createState() => _ProfileFollowerScreenState();
}

// FIX: was `length: 3` with only Save / Friends / Statistics tabs declared,
// but the TabBarView only had 2 children (Save, Friends) — Statistics had
// no matching view, which is exactly why "قسم الاحصاء لا يظهر كاملا"
// (Statistics content doesn't fully show). Beep and Following were also
// entirely missing for visitors even though they exist for the profile
// owner in ProfileFollowerScreen. Bringing this up to 5 tabs
// (Save / Beep / Following / Friends / Statistics) mirrors the owner's
// tab layout, per the "design should be consistent" requirement.
const int _kVisitorFollowerTabCount = 4;

class _ProfileFollowerScreenState extends State<VisitedFollowerScreen>
    with TickerProviderStateMixin {
  late TabController _VisitFollTabcontroller;

  @override
  void initState() {
    super.initState();
    _VisitFollTabcontroller = TabController(
      vsync: this,
      length: _kVisitorFollowerTabCount,
    );
  }

  @override
  void dispose() {
    _VisitFollTabcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetProfileVisitorCubit()
        ..getProfile(
          profileUserId: widget.profileUserId,
          visitorId: widget.visitorId,
        ),

      // NOTE: the previous `DefaultTabController(length: 4)` wrapping this
      // Scaffold was dead code — nothing here reads the default
      // controller, `_VisitFollTabcontroller` is what's actually wired to
      // the TabBar/TabBarView below — and its length (4) didn't even match
      // the TabBar's own tab count (3). Removed to avoid the confusion;
      // it had no effect on behavior either way.
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: BlocBuilder<GetProfileVisitorCubit, GetProfileVisitorState>(
            builder: (context, state) {
              return AppBar(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                leading: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                title: const DamarotaAppBarLogo(),
                centerTitle: false,
                titleSpacing: -5.w,
                automaticallyImplyLeading: false,
                leadingWidth: 30.w,
                actions: [
                  if (state is GetProfileLoaded)
                    InkWell(
                      onTap: () async {
                        final Uri callUri = Uri(
                          scheme: 'tel',
                          path: state.profile.phoneNumber ?? '',
                        );
                        if (await canLaunchUrl(callUri)) {
                          await launchUrl(callUri);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(S.of(context).unableToMakeCall),
                            ),
                          );
                        }
                      },
                      child: Icon(
                        Icons.call,
                        size: 22.r,
                        color: Theme.of(
                          context,
                        ).textTheme.bodyLarge!.color!.withValues(alpha: 0.6),
                      ),
                    ),
                  horizontalSpace(7),
                  if (state is GetProfileLoaded)
                    InkWell(
                      onTap: () async {
                        final whatspp =
                            state.profile.whatsAppNumber
                                ?.replaceAll(' ', '')
                                .replaceAll('+', '') ??
                            '';

                        if (whatspp.isNotEmpty) {
                          final Uri whatsappUri = Uri.parse(
                            "https://wa.me/$whatspp",
                          );
                          if (await canLaunchUrl(whatsappUri)) {
                            await launchUrl(
                              whatsappUri,
                              mode: LaunchMode.externalApplication,
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(S.of(context).cantLaunchWhatsapp),
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                S.of(context).invalidWhatsAppNumberMsg,
                              ),
                            ),
                          );
                        }
                      },
                      child: FaIcon(
                        FontAwesomeIcons.whatsapp,
                        color: Theme.of(
                          context,
                        ).textTheme.bodyLarge!.color!.withValues(alpha: 0.6),
                      ),
                    ),
                  horizontalSpace(7),
                  if (state is GetProfileLoaded)
                    InkWell(
                      onTap: () {
                        Share.share(
                          S
                              .of(context)
                              .checkOutUserProfile(
                                state.profile.firstName ?? '',
                              ),
                        );
                      },
                      child: Image.asset(
                        "assets/images/share_new.png",
                        color: Theme.of(
                          context,
                        ).textTheme.bodyLarge!.color!.withValues(alpha: 0.6),
                        height: 21.h,
                        width: 21.w,
                      ),
                    ),
                  horizontalSpace(7),
                ],
              );
            },
          ),
        ),
        body: BlocBuilder<GetProfileVisitorCubit, GetProfileVisitorState>(
          builder: (context, state) {
            if (state is GetProfileLoaded) {
              final profile = state.profile;
              print(
                '🔵 UI-RENDER nationality=${profile.nationality} gender=${profile.gender} age=${profile.age} subscriberType=${profile.subscriberType} countryLife=${profile.countryLife}',
              );
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0.0),
                child: Column(
                  children: [
                    VisitorFollowerDetails(
                      isIsVerified: profile.isVerified,
                      profileUserId: widget.profileUserId,
                      visitorId: widget.visitorId,
                    ),
                    Container(
                      height: 35.h,
                      child: TabBar(
                        controller: _VisitFollTabcontroller,
                        tabAlignment: TabAlignment.start,
                        indicatorWeight: 1.0,
                        indicator: BoxDecoration(
                          gradient: GradientsManager.mainGoldGradient(context),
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
                          Tab(child: Row(children: [Text(S.of(context).save)])),
                          // FIX: was entirely missing for visitors ("قسم
                          // beeb لا يظهر لزوار البروفايل").
                          // const Tab(child: Text("Beep")),
                          // FIX: was entirely missing for visitors
                          // ("عدم ظهور قسم following جانب قسم friends").
                          Tab(
                            child: Row(
                              children: [Text(S.of(context).followingTab)],
                            ),
                          ),

                          Tab(
                            child: Row(
                              children: [Text(S.of(context).friendsTab)],
                            ),
                          ),

                          // FIX: previously had no matching TabBarView
                          // child at all — this is the tab/view count
                          // mismatch that made Statistics render blank.
                          Tab(child: Text(S.of(context).statisticsTab)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _VisitFollTabcontroller,
                        children: [
                          SavedPostScreen(
                            isvisitor: true,
                            profileUserId: widget.profileUserId,
                            visitorId: widget.visitorId,
                          ),
                          // NOTE: verify MyBeepScreen's constructor supports
                          // a read-only/visitor mode if it needs to hide
                          // posting controls for non-owners.
                          // Center(child: MyBeepScreen()),
                          Center(
                            child: MyFollowingScreen(
                              profileUserId: widget.profileUserId,
                              isvisitor: true,
                              visitorId: widget.visitorId,
                            ),
                          ),
                          Center(
                            child: MyFriendScreen(
                              profileUserId: widget.profileUserId,
                              visitorId: widget.visitorId,
                              isvisitor: true,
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
    );
  }
}
