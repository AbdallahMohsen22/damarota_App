import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/update_Profile_SubscriberScreen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/widget/profie_details_with_cover_image.dart';
import 'package:damarota_new/features/home/widgets/user_notification.dart';
import 'package:damarota_new/features/myAbout/myAbout_screen.dart';
import 'package:damarota_new/features/myFollowers/myFollowrs_screen.dart';
import 'package:damarota_new/features/myfollowing/myfollowing_screen.dart';
import 'package:damarota_new/features/posts/post_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../core/helpers/DeepLinkConstants.dart';
import '../../../../../core/services/DynamicLinkService.dart';
import '../../../../../core/theming/gradientscolor.dart';
import '../../../../chat/screens/chat_users_screen.dart';
import '../../../../chat/widgets/chat_unread_badge_icon.dart';
import '../../../../myFollowers/myFriends_screen.dart';
import '../../../../my_today_motors/my_today_posts.dart';
import '../../../../reels/add_reels.dart';
import '../../../../reels/cuibt/reels_cuibt.dart';
import '../../../../reels/reels_screen.dart';
import '../../../../share/share_dialog.dart';
import '../../../../sold_posts/sold_cuibt.dart';
import '../../../../sold_posts/sold_posts_screen.dart';
import '../../../../stories/add_story.dart';
import '../../../../stories/cuibt/stories_cuibt.dart';
import '../../../../stories/edit_story_dialog.dart';
import '../../../../stories/model/stories_model.dart';
import '../../../../stories/stories_screen.dart';
import '../profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../profile_follower_screen/get_profile_data/get_profile_state.dart';
import 'User_Statistics/StatisticsScreen.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'widget/FormSelectionDialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late TabController _profileTabcontroller;
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _profileTabcontroller = TabController(vsync: this, length: 10);
  }

  @override
  void dispose() {
    _profileTabcontroller.dispose();
    super.dispose();
  }

  void showAddStoryDialog(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      builder: (context) => const AddStoryDialogContent(),
    );
  }

  void showAddReelDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      builder: (context) => const AddReelDialogContent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide > 600;

    return ChatUnreadProvider(
      child: BlocProvider(
        create: (context) => GetProfileCubit()..getProfile(uId!),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => StoriesCubit(Dio())..fetchStories(uId!),
            ),
            BlocProvider(
              create: (context) => ReelsCubit(Dio())..fetchReels(uId!),
            ),
          ],
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              leading: InkWell(
                onTap: () => context.pushReplacementNamed(Routes.homeScreen),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                  size: 20,
                ),
              ),
              title: const DamarotaAppBarLogo(),
              centerTitle: false,
              titleSpacing: -5.w,
              automaticallyImplyLeading: false,
              leadingWidth: 30.w,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Row(
                    children: [
                      _buildIconWithLabel(
                        context,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const UserNotification(isProfile: true),
                          ),
                        ),
                        imagePath: 'assets/images/notificationspp.png',
                        label: S.of(context).notification,
                      ),
                      horizontalSpace(7),
                      _ChatIconWithLabel(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChatUsersScreen(),
                          ),
                        ),
                      ),
                      horizontalSpace(7),
                      _buildIconWithLabel(
                        context,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const UpdateProfileSubscriberScreen(),
                          ),
                        ),
                        imagePath: 'assets/images/edite0.png',
                        label: S.of(context).editProfile,
                      ),
                      horizontalSpace(7),
                      _buildIconWithLabel(
                        context,
                        onTap: () => showPostStoryReelsDialog(context),
                        imagePath: 'assets/images/add.png',
                        label: S.of(context).add,
                      ),
                      horizontalSpace(7),
                      _buildIconWithLabel(
                        context,
                        onTap: () {
                          final profile = context
                              .read<GetProfileCubit>()
                              .userProfile;
                          final name =
                              '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}'
                                  .trim();
                          final userId = profile?.id ?? '';

                          final link = DeepLinkConstants.profileDeepLink(
                            userId,
                          );
                          final shareText =
                              '${S.of(context).checkMyProfile}\n\n'
                              '$name\n\n'
                              '$link';
                          Share.share(shareText);
                        },
                        imagePath: 'assets/images/share_new.png',
                        label: S.of(context).share,
                        imageHeight: 21,
                        imageWidth: 20,
                        opacity: 0.6,
                      ),
                      horizontalSpace(7),
                      _buildIconWithLabel(
                        context,
                        onTap: () => setState(() => _isGridView = !_isGridView),
                        imagePath: 'assets/images/grid.png',
                        label: S.of(context).grid,
                        imageHeight: 21,
                        imageWidth: 20,
                        isActive: _isGridView,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: WillPopScope(
              onWillPop: () async {
                context.pushReplacementNamed(Routes.homeScreen);
                return false;
              },
              child: BlocBuilder<GetProfileCubit, GetProfileState>(
                builder: (context, state) {
                  if (state is GetProfileLoaded) {
                    final profile = state.profile;

                    return Column(
                      children: [
                        // ── Profile header ──────────────────────────
                        FadeInRight(
                          child: ProfileDetailsWithCoverImage(
                            isIsVerified: profile.isVerified,
                            isVerifiedSeller: profile.isVerifiedSeller ?? false,
                            isrent: profile.businessCity == 'Rental',
                          ),
                        ),

                        // ── Sticky tab bar ───────────────────────────
                        Container(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          child: TabBar(
                            controller: _profileTabcontroller,
                            tabAlignment: isTablet
                                ? TabAlignment.fill
                                : TabAlignment.start, // 👈
                            isScrollable:
                                !isTablet, // 👈 على الموبايل true زي ما هو، على التابلت false
                            indicatorWeight: 1.0,
                            indicator: BoxDecoration(
                              gradient: GradientsManager.mainGoldGradient(
                                context,
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            dividerColor: Colors.transparent,
                            indicatorColor: ColorsManager.deepGold(context),
                            unselectedLabelColor: Theme.of(
                              context,
                            ).textTheme.bodyLarge!.color,
                            labelStyle: isTablet
                                ? TextStyles.font10BlackBold(context)
                                : MediaQuery.of(context).size.width <= 360
                                ? TextStyles.font12WhiteBold(context)
                                : MediaQuery.of(context).size.width <= 390
                                ? TextStyles.font13WhiteBold(context)
                                : TextStyles.font14WhiteBold(context),
                            unselectedLabelStyle: isTablet
                                ? TextStyles.font10BlackBold(context)
                                : MediaQuery.of(context).size.width <= 360
                                ? TextStyles.font12BlackBold(context)
                                : MediaQuery.of(context).size.width <= 390
                                ? TextStyles.font13BlackBold(context)
                                : TextStyles.font15BlackBold(context),
                            tabs: [
                              Tab(text: '${S.of(context).postsTab} '),
                              Tab(text: S.of(context).soldTab),
                              Tab(text: S.of(context).trends),
                              Tab(text: S.of(context).flashs),
                              Tab(text: S.of(context).turbos),
                              Tab(text: S.of(context).followingTab),
                              Tab(text: S.of(context).followersTab),
                              Tab(text: S.of(context).friendsTab),
                              Tab(text: '${S.of(context).statisticsTab} '),
                              Tab(text: '${S.of(context).aboutTab} '),
                            ],
                          ),
                        ),

                        // ── Tab content — scrolls independently ──────
                        Expanded(
                          child: TabBarView(
                            controller: _profileTabcontroller,
                            children: [
                              PostScreen(
                                isProfile: true,
                                profileUserId: profile.id,
                                isGridView: _isGridView,
                              ),
                              BlocProvider(
                                create: (_) => AddPostOnSoldCubit(),
                                child: SoldPostScreen(
                                  profileUserId: profile.id,
                                ),
                              ),

                              Center(
                                child: ReelsScreen(
                                  profileUserId: profile.id!,
                                  externalCubit: context.read<ReelsCubit>(),
                                ),
                              ),
                              Center(child: StoriesScreen()),
                              Center(
                                child: MyTodayMotorScreen(
                                  profileUserId: profile.id,
                                ),
                              ),
                              Center(
                                child: MyFollowingScreen(
                                  profileUserId: profile.id,
                                ),
                              ),
                              const Center(child: MyFollowersscreen()),
                              Center(
                                child: MyFriendScreen(
                                  profileUserId: uId!,
                                  isvisitor: false,
                                ),
                              ),
                              Center(
                                child: StatisticsScreenPro(profile: profile),
                              ),
                              MyAboutScreen(
                                profileUserId: profile.id!,
                                initialAbout: profile.about ?? '',
                                initialSocialLinks: profile.socialLinks ?? {},
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Center(child: Text(S.of(context).loadingDots));
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── About check before posting ──────────────────────────────────
  void _showFormSelection(
    BuildContext context,
    String formType,
    VoidCallback onFormSelected,
  ) async {
    final profile = context.read<GetProfileCubit>().userProfile;
    final aboutIsEmpty =
        profile?.about == null || profile!.about!.trim().isEmpty;

    if (aboutIsEmpty) {
      final shouldRedirect = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            S.of(context).completeYourProfile,
            style: TextStyles.font16BlackBold(context),
            textAlign: TextAlign.center,
          ),
          content: Text(
            S.of(context).pleaseAddAboutBeforePosting,
            style: TextStyles.font14GrayRegular(context),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                S.of(context).goToProfile,
                style: TextStyle(
                  foreground: ColorsManager.deepGoldPaint(context),
                ),
              ),
            ),
          ],
        ),
      );

      if (shouldRedirect == true) {
        _profileTabcontroller.animateTo(9);
      }
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (formDialogContext) => FormSelectionDialog(
        formType: formType,
        onDamarotaFormSelected: () {
          Navigator.pop(formDialogContext);
          onFormSelected();
        },
      ),
    );
  }

  String timeAgo(String createdAt) {
    final difference = DateTime.now().difference(DateTime.parse(createdAt));
    if (difference.inDays > 1) return '${difference.inDays}d';
    if (difference.inHours >= 1) return '${difference.inHours}h';
    if (difference.inMinutes >= 1) return '${difference.inMinutes}m';
    return 'Just now';
  }

  void showEditStoryDialog(BuildContext context, Story story) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => EditStoryDialogContent(
        storyId: story.story.storyId,
        initialTitle: story.story.storyText ?? '',
        initialGate: story.story.gate ?? '',
        initialCondition: story.story.condition ?? '',
        initialImagePaths: story.story.storyPaths ?? [],
      ),
    );
  }

  void showPostStoryReelsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (BuildContext bottomSheetContext) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              verticalSpace(12),
              if (profileBusinessCity != 'Jobs')
                AddItemTile(
                  imagePath: 'assets/images/add_post.png',
                  title: S.of(context).addPost,
                  subtitle: S.of(context).addNewPost,
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _showFormSelection(
                      context,
                      'post',
                      () => context.pushNamed(Routes.categoryCarScreen),
                    );
                  },
                ),
              if (profileBusinessCity == 'Jobs')
                AddItemTile(
                  imagePath: 'assets/images/add_post.png',
                  title: S.of(context).addJobsPost,
                  subtitle: S.of(context).addNewJobsPost,
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _showFormSelection(
                      context,
                      'post',
                      () => context.pushNamed(Routes.addJobsPostScreen),
                    );
                  },
                ),
              AddItemTile(
                imagePath: 'assets/images/add_story.png',
                title: S.of(context).addFlash,
                subtitle: S.of(context).addNewFlash,
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _showFormSelection(
                    context,
                    'flash',
                    () => showAddStoryDialog(context),
                  );
                },
              ),
              AddItemTile(
                imagePath: 'assets/images/add_reels.png',
                title: S.of(context).addTrend,
                subtitle: S.of(context).addNewTrend,
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _showFormSelection(
                    context,
                    'trend',
                    () => showAddReelDialog(context),
                  );
                },
              ),
              AddItemTile(
                imagePath: 'assets/images/add_turbo.png',
                title: S.of(context).addTurbo,
                subtitle: S.of(context).addTurbo,
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _showFormSelection(
                    context,
                    'turbo',
                    () => context.pushNamed(Routes.addTodayMotors),
                  );
                },
              ),
              verticalSpace(12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIconWithLabel(
    BuildContext context, {
    required VoidCallback onTap,
    required String imagePath,
    required String label,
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
          Text(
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

class AddItemTile extends StatelessWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const AddItemTile({
    Key? key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ColorsManager.softGold(context).withValues(alpha: 0.25),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            ColoredBox(
              color: Colors.white,
              child: Image.asset(imagePath, height: 40, width: 40),
            ),
            horizontalSpace(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyles.font14BlackBold(context)),
                  verticalSpace(3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font13GrayRegular(context),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: ColorsManager.secondaryText(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatIconWithLabel extends StatelessWidget {
  final VoidCallback onTap;
  const _ChatIconWithLabel({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: ChatUnreadBadgeIcon(
              iconSize: 18,
              // color: Theme.of(context).textTheme.bodyLarge?.color,
              color: const Color(0xFF9E9E9E).withValues(alpha: 0.7),
              navigateOnTap: false, // احنا بنتحكم في التنقل من onTap فوق
            ),
          ),
          Text(
            S
                .of(context)
                .chats, // أو S.of(context).chats لو ضيفتها في ar.arb/en.arb
            style: TextStyles.font8BlackRegular(context),
          ),
        ],
      ),
    );
  }
}
