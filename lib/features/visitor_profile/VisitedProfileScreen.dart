import 'package:animate_do/animate_do.dart';
import 'package:damarota_new/features/myFollowers/myFollowrs_screen.dart';
import 'package:damarota_new/features/visitor_profile/widgets/visitorprofile_details.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/helpers/spacing.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/gradientscolor.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/damarota_logo.dart';
import '../../generated/l10n.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/User_Statistics/StatisticsScreen.dart';
import '../myAbout/myAbout_screen.dart';
import '../myFollowers/myFriends_screen.dart';
import '../my_today_motors/my_today_posts.dart';
import '../myfollowing/myfollowing_screen.dart';
import '../posts/post_screen.dart';
import '../reels/cuibt/reels_cuibt.dart';
import '../reels/reels_screen.dart';
import '../share/share_dialog.dart';
import '../sold_posts/sold_cuibt.dart';
import '../sold_posts/sold_posts_screen.dart';
import '../stories/cuibt/stories_cuibt.dart';
import '../stories/stories_screen.dart';
import 'cubit/getprofile_visitor_cubit.dart';
import 'cubit/getprofile_visitor_state.dart';

class VisitedProfileScreen extends StatefulWidget {
  final String visitorId;
  final String profileUserId;
  final String? profileusername;

  const VisitedProfileScreen({
    super.key,
    required this.visitorId,
    required this.profileUserId,
    this.profileusername,
  });

  @override
  State<VisitedProfileScreen> createState() => _VisitedProfileScreenState();
}

class _VisitedProfileScreenState extends State<VisitedProfileScreen>
    with TickerProviderStateMixin {
  TabController? _visitorprofileTabcontroller;
  final ScrollController _scrollController = ScrollController();

  // ✅ FIX: كان الـ TabController بيتعمل بطول ثابت (length: 9) في initState
  // من غير ما يكون فيه بيانات البروفايل لسه. ده كان بيخلي كل التابات
  // (Posts/Trends/Flashs/Turbos) تظهر حتى لو اليوزر Follower ومعندوش
  // أي محتوى فعلي، فبتظهر شاشات فاضية "No posts found" في كل تاب.
  //
  // الحل: بنبني الـ TabController بعد ما تجيلنا بيانات البروفايل من
  // الـ Cubit (getProfile)، وبنحدد عدد التابات ديناميكيًا حسب نوع
  // اليوزر: لو Follower بنشيل التابات الأربعة دي ونسيب بس
  // Following/Followers/Friends/Statistics/About.
  bool _tabControllerInitialized = false;

  @override
  void dispose() {
    _visitorprofileTabcontroller?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initTabController(bool isFollowerType) {
    if (_tabControllerInitialized) return;
    final length = isFollowerType ? 5 : 10;
    _visitorprofileTabcontroller = TabController(vsync: this, length: length);
    _tabControllerInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetProfileVisitorCubit()
        ..getProfile(
          profileUserId: widget.profileUserId,
          visitorId: widget.visitorId,
        ),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                StoriesCubit(Dio())..fetchStories(widget.profileUserId),
          ),
          BlocProvider(
            create: (context) =>
                ReelsCubit(Dio())..fetchReels(widget.profileUserId),
          ),
        ],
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
                                  content: Text(
                                    S.of(context).cantLaunchWhatsapp,
                                  ),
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

                // ✅ FIX: بنحدد هنا هل اليوزر ده Follower (معندوش محتوى
                // زي بوستس/تريندز/فلاشس/توربوز) ولا Subscriber، وبنبني
                // الـ TabController على أساسها مرة واحدة بس.
                final bool isFollowerType =
                    profile.subscriberType == "Follower";
                _initTabController(isFollowerType);

                return NestedScrollView(
                  controller: _scrollController,
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            FadeInRight(
                              child: VisitorProfileDetailss(
                                isIsVerified: profile.isVerified,
                                profileUserId: widget.profileUserId,
                                visitorId: widget.visitorId,
                                isrent: profile.businessCity == "Rental",
                              ),
                            ),
                          ],
                        ),
                      ),

                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _StickyTabBarDelegate(
                          child: TabBar(
                            controller: _visitorprofileTabcontroller,
                            tabAlignment: TabAlignment.start,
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
                            indicatorColor: ColorsManager.deepGold(context),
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
                                : TextStyles.font15BlackBold(context),
                            // ✅ FIX: تابات Posts/Trends/Flashs/Turbos
                            // بتظهر بس لو اليوزر Subscriber (عنده محتوى).
                            // الـ Follower بيشوف بس Following/Followers/
                            // Friends/Statistics/About.
                            tabs: [
                              if (!isFollowerType) ...[
                                Tab(text: S.of(context).postsTab),
                                Tab(text: S.of(context).soldTab),
                                Tab(text: S.of(context).trends),
                                Tab(text: S.of(context).flashs),
                                Tab(text: S.of(context).turbos),
                              ],
                              Tab(text: S.of(context).followingTab),
                              Tab(text: S.of(context).followersTab),
                              Tab(text: S.of(context).friendsTab),
                              Tab(text: S.of(context).statisticsTab),
                              Tab(text: S.of(context).aboutTab),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _visitorprofileTabcontroller,
                    children: [
                      // ✅ نفس المنطق: الشاشات دي بتتضاف بس لو مش Follower
                      if (!isFollowerType) ...[
                        PostScreen(
                          isvisitor: true,
                          isProfile: false,
                          profileUserId: widget.profileUserId,
                          visitorId: widget.visitorId,
                        ),
                        BlocProvider(
                          create: (_) => AddPostOnSoldCubit(),
                          child: SoldPostScreen(
                            profileUserId: widget.profileUserId,
                            visitorId: widget.visitorId,
                            isvisitor: true,
                          ),
                        ),
                        Center(
                          child: ReelsScreen(
                            isvisitor: true,
                            profileUserId: widget.profileUserId,
                            externalCubit: context.read<ReelsCubit>(),
                          ),
                        ),
                        Center(child: StoriesScreen(isvisitor: true)),
                        Center(
                          child: MyTodayMotorScreen(
                            isvisitor: true,
                            profileUserId: widget.profileUserId,
                          ),
                        ),
                      ],
                      Center(
                        child: MyFollowingScreen(
                          isvisitor: true,
                          profileUserId: widget.profileUserId,
                          visitorId: widget.visitorId,
                        ),
                      ),
                      const Center(child: MyFollowersscreen()),
                      Center(
                        child: MyFriendScreen(
                          profileUserId: widget.profileUserId,
                          visitorId: widget.visitorId,
                          isvisitor: true,
                        ),
                      ),
                      Center(child: StatisticsScreenPro(profile: profile)),
                      MyAboutScreen(
                        isvisitor: true,
                        profileUserId: widget.profileUserId,
                      ),
                    ],
                  ),
                );
              } else if (state is GetProfileError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          state.error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
        ),
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar child;

  _StickyTabBarDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  double get maxExtent => child.preferredSize.height;

  @override
  double get minExtent => child.preferredSize.height;

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}
