import 'dart:async';
import 'dart:typed_data';
import 'dart:developer';
import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:dio/dio.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/custome_loader.dart';
import '../../../../core/helpers/skeleton_box.dart';
import '../../../../core/live_updates_bus.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/services/reel_cache_service.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/gradientscolor.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/widgets/damarota_logo.dart';
import '../../../../core/widgets/reusableborderedimage.dart';
import '../../../Get_all_reels/cuibt/all_reels_cuibt.dart';
import '../../../Get_all_reels/cuibt/all_reels_state.dart';
import '../../../Get_all_stories/cuibt/all_stories_cuibt.dart';
import '../../../Get_all_stories/cuibt/all_stories_state.dart';
import '../../../compare/compare_sheet.dart';
import '../../../follow/follow_cuibt.dart';
import '../../../like_on_post/cuibt/like_post_cuibt.dart';
import '../../../my_today_motors/cuibt/today_motor_cuibt.dart';
import '../../../post/cubit/post_thumbnail_cubit.dart';
import '../../../post/model/post_model.dart';
import '../../../post/post_view.dart';
import '../../../post/widgets/PostViewCompact.dart';
import '../../../share/CounterBottomBar.dart';
import '../../../share/MainBottomBar.dart';
import '../../../share/SteeringBottomBar.dart';
import '../../../stories/model/stories_model.dart';
import '../../../sub_categories/sub_category_screen.dart';
import '../../cubit/app_cubit/app_cubit.dart';
import '../../cubit/app_cubit/app_states.dart';
import '../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_state.dart';
import '../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/widget/today_motors_screen.dart';
import 'cubit/SellCubit.dart';
import 'package:damarota_new/features/reels/model/reels_model.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:damarota_new/generated/l10n.dart';

class SellScreen extends StatefulWidget {
  final int? subcat;
  final int? maincat;
  final ScrollController? scrollController;

  const SellScreen({
    super.key,
    this.subcat,
    this.maincat,
    this.scrollController,
  });

  @override
  State<SellScreen> createState() => _SellScreenState();
}

// maincat: 2,
// subcat: 16,
// key: ValueKey('sell-2-16'),
Future<Uint8List?> _getThumbnailCached(String videoUrl) {
  return ThumbnailCacheService.getThumbnail(videoUrl);
}
// ── Skeleton helpers for horizontal media cards ───────────────────────────────

/// Skeleton for a vertical story/reel card in the horizontal strip
Widget _buildMediaCardSkeleton({
  required double width,
  required double height,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 5.0.w, vertical: 1.0.h),
    child: SkeletonBox(width: width, height: height, borderRadius: 20),
  );
}

/// Skeleton for a narrow turbo motor card
Widget _buildMotorCardSkeleton({
  required double width,
  required double height,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 5.0.w, vertical: 1.0.h),
    child: SkeletonBox(width: width, height: height, borderRadius: 7),
  );
}

/// Full skeleton for the horizontal stories/reels strip
Widget buildHorizontalStripSkeleton({
  required double width,
  required double height,
  bool narrow = false,
}) {
  return ListView.builder(
    scrollDirection: Axis.horizontal,
    physics: const BouncingScrollPhysics(),
    itemCount: 6,
    itemBuilder: (_, __) => narrow
        ? _buildMotorCardSkeleton(width: width, height: height)
        : _buildMediaCardSkeleton(width: width, height: height),
  );
}

/// Skeleton for a full-height post card in the posts list
Widget buildPostCardSkeleton(BuildContext context) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // header row: avatar + username
        Row(
          children: [
            SkeletonCircle(size: 38),
            SizedBox(width: 10.w),
            SkeletonBox(width: 120.w, height: 13.h, borderRadius: 6),
          ],
        ),
        SizedBox(height: 8.h),
        // main image area
        SkeletonBox(
          width: double.infinity,
          height: MediaQuery.of(context).size.width * 0.6,
          borderRadius: 10,
        ),
        SizedBox(height: 8.h),
        // title line
        SkeletonBox(width: 200.w, height: 14.h, borderRadius: 6),
        SizedBox(height: 6.h),
        // subtitle line
        SkeletonBox(width: 140.w, height: 12.h, borderRadius: 6),
        SizedBox(height: 6.h),
        // action row
        Row(
          children: [
            SkeletonBox(width: 60.w, height: 12.h, borderRadius: 6),
            SizedBox(width: 12.w),
            SkeletonBox(width: 60.w, height: 12.h, borderRadius: 6),
            SizedBox(width: 12.w),
            SkeletonBox(width: 60.w, height: 12.h, borderRadius: 6),
          ],
        ),
      ],
    ),
  );
}

class _SellScreenState extends State<SellScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  TabController? _storyTabcontroller;

  bool showFullPosts = true;
  int lastIndex = 0;
  late final ValueNotifier<int> _lastIndexNotifier;
  double _lastScrollOffset = 0.0;
  bool _showCenterImage = true;
  Timer? _showTimer;
  bool? _lastBottomBarVisibility;

  late final AllStoriesCubit _storiesCubit;
  late final AllReelsCubit _reelsCubit;
  late final TodayMotorCubit _todayMotorCubit;
  late final SellCubit _sellCubit;

  int _lastSeenStoriesVersion = 0;
  int _lastSeenReelsVersion = 0;
  int _lastSeenTodayMotorVersion = 0;

  int? _lastKnownAppTabIndex;

  @override
  void initState() {
    super.initState();

    _lastIndexNotifier = ValueNotifier(0);
    _storyTabcontroller = TabController(vsync: this, length: 3);

    _storiesCubit = AllStoriesCubit(Dio());
    _reelsCubit = AllReelsCubit(Dio());
    _todayMotorCubit = TodayMotorCubit();
    _sellCubit = SellCubit(dio);

    _lastSeenStoriesVersion = AllStoriesCubit.refreshVersion;
    _lastSeenReelsVersion = AllReelsCubit.refreshVersion;
    _lastSeenTodayMotorVersion = TodayMotorCubit.refreshVersion;

    LiveUpdatesBus.storiesVersion.addListener(_onStoriesLiveUpdate);
    LiveUpdatesBus.reelsVersion.addListener(_onReelsLiveUpdate);
    LiveUpdatesBus.todayMotorVersion.addListener(_onTodayMotorLiveUpdate);

    _sellCubit.setCategory(widget.maincat!, widget.subcat!);

    // تعديل الـ businessGate هنا
    _sellCubit.setBusinessGate(widget.subcat == 16 ? 'Rental' : 'Sell');

    _storiesCubit.fetchStories(
      catId: widget.subcat!,
      // تعديل الـ gate هنا
      // gate: widget.subcat == 16 ? null : 'Sell',
      gate: null,
      page: 1,
      pageSize: 20,
    );
    _reelsCubit.fetchReels(
      // catId: widget.subcat ?? 1,
      catId: widget.subcat!,
      userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
      // gate: widget.subcat == 16 ? 'Rental' : 'Sell', // was: null
      gate: null,
      page: 1,
      pageSize: 20,
    );

    _todayMotorCubit.getAllTodayMotor(
      // subCatId: widget.subcat == 16 ? 2 : widget.subcat!,
      subCatId: widget.subcat!,
      userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
      // تعديل الـ businessGate هنا
      businessGate: widget.subcat == 16 ? null : 'Sell',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupScrollListener();
    });
  }

  void _checkTabActivation(BuildContext context) {
    final expectedIndex = widget.subcat == 16 ? 4 : 0;
    final currentIndex = AppCubit.get(context).currentIndex;

    if (_lastKnownAppTabIndex == null) {
      _lastKnownAppTabIndex = currentIndex;
      return;
    }

    final justBecameActive =
        currentIndex == expectedIndex && _lastKnownAppTabIndex != expectedIndex;
    _lastKnownAppTabIndex = currentIndex;

    if (justBecameActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _storiesCubit.fetchStories(
          catId: widget.subcat!,
          gate: null,
          page: 1,
          pageSize: 20,
          forceRefresh: true,
        );
        _reelsCubit.fetchReels(
          catId: widget.subcat!,
          userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
          gate: null,
          page: 1,
          pageSize: 20,
          forceRefresh: true,
        );
        _todayMotorCubit.getAllTodayMotor(
          subCatId: widget.subcat!,
          userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
          businessGate: widget.subcat == 16 ? null : 'Sell',
          forceRefresh: true,
        );
      });
    }
  }

  void _onStoriesLiveUpdate() {
    if (!mounted) return;
    _storiesCubit.fetchStories(
      catId: widget.subcat!,
      // gate: widget.subcat == 16 ? null : 'Sell',
      gate: null,
      page: 1,
      pageSize: 20,
      forceRefresh: true,
    );
  }

  void _onReelsLiveUpdate() {
    if (!mounted) return;
    _reelsCubit.fetchReels(
      catId: widget.subcat ?? 1,
      userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
      // gate: widget.subcat == 16 ? 'Rental' : 'Sell',
      gate: null,
      page: 1,
      pageSize: 20,
      forceRefresh: true,
    );
  }

  void _onTodayMotorLiveUpdate() {
    if (!mounted) return;
    _todayMotorCubit.getAllTodayMotor(
      // subCatId: widget.subcat == 16 ? 2 : widget.subcat!,
      subCatId: widget.subcat!,
      userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
      businessGate: widget.subcat == 16 ? null : 'Sell',
      forceRefresh: true,
    );
  }

  void _refreshTopSectionIfNeeded() {
    if (AllStoriesCubit.refreshVersion != _lastSeenStoriesVersion) {
      _lastSeenStoriesVersion = AllStoriesCubit.refreshVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _storiesCubit.fetchStories(
          catId: widget.subcat!,
          // gate: widget.subcat == 16 ? null : 'Sell',
          gate: null,
          page: 1,
          pageSize: 20,
          forceRefresh: true,
        );
      });
    }

    if (AllReelsCubit.refreshVersion != _lastSeenReelsVersion) {
      _lastSeenReelsVersion = AllReelsCubit.refreshVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _reelsCubit.fetchReels(
          catId: widget.subcat ?? 1,
          userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
          // gate: widget.subcat == 16 ? 'Rental' : 'Sell',
          gate: null,
          page: 1,
          pageSize: 20,
          forceRefresh: true,
        );
      });
    }

    if (TodayMotorCubit.refreshVersion != _lastSeenTodayMotorVersion) {
      _lastSeenTodayMotorVersion = TodayMotorCubit.refreshVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _todayMotorCubit.getAllTodayMotor(
          // subCatId: widget.subcat == 16 ? 2 : widget.subcat!,
          subCatId: widget.subcat!,
          userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
          businessGate: widget.subcat == 16 ? null : 'Sell',
          forceRefresh: true,
        );
      });
    }
  }

  void _setupScrollListener() {
    if (widget.scrollController == null) {
      print("Scroll controller is null");
      return;
    }

    widget.scrollController!.removeListener(_onScroll);
    widget.scrollController!.addListener(_onScroll);

    // FIX: resync with the actual cubit state on (re)attach, so a stale
    // cached value from a previous tab visit can't block the first toggle.
    _lastBottomBarVisibility = AppCubit.get(context).isBottomBarVisible;

    print(
      "Scroll listener attached. Has clients: ${widget.scrollController!.hasClients}",
    );
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (!mounted || controller == null || !controller.hasClients) return;

    final currentOffset = controller.offset;
    final direction = controller.position.userScrollDirection;

    if (_showCenterImage) {
      setState(() => _showCenterImage = false);
    }
    _showTimer?.cancel();
    _showTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showCenterImage = true);
      }
    });

    // FIX (issue #1): drive visibility off scroll DIRECTION instead of a
    // fixed pixel-delta threshold. The old `delta.abs() < 12` check could
    // silently swallow every frame's movement on some devices/scroll
    // speeds, so the bar simply never hid or reappeared for that user.
    bool shouldShowBottomBar;
    if (currentOffset <= 50) {
      shouldShowBottomBar = true;
    } else if (direction == ScrollDirection.reverse) {
      shouldShowBottomBar = false; // scrolling down -> hide
    } else if (direction == ScrollDirection.forward) {
      shouldShowBottomBar = true; // scrolling up -> show
    } else {
      shouldShowBottomBar = _lastBottomBarVisibility ?? true;
    }

    if (_lastBottomBarVisibility != shouldShowBottomBar) {
      AppCubit.get(context).changeBottomBarVisibility(shouldShowBottomBar);
      _lastBottomBarVisibility = shouldShowBottomBar;
    }

    _lastScrollOffset = currentOffset;
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    _storyTabcontroller?.dispose();
    _lastIndexNotifier.dispose();
    _showTimer?.cancel();
    // _thumbnailFutures.clear();

    _storiesCubit.close();
    _reelsCubit.close();
    _todayMotorCubit.close();
    _sellCubit.close();

    LiveUpdatesBus.storiesVersion.removeListener(_onStoriesLiveUpdate);
    LiveUpdatesBus.reelsVersion.removeListener(_onReelsLiveUpdate);
    LiveUpdatesBus.todayMotorVersion.removeListener(_onTodayMotorLiveUpdate);

    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure listener is attached when dependencies change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupScrollListener();
    });
  }

  @override
  void didUpdateWidget(covariant SellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.subcat != oldWidget.subcat ||
        widget.maincat != oldWidget.maincat) {
      context.read<AllStoriesCubit>().fetchStories(
        catId: widget.subcat!,
        // تعديل الـ gate هنا
        // gate: widget.subcat == 16 ? null : 'Sell',
        gate: null,
        page: 1,
        pageSize: 20,
      );

      _reelsCubit.fetchReels(
        catId: widget.subcat ?? 1,
        userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
        // gate: widget.subcat == 16 ? 'Rental' : 'Sell', // was: null
        gate: null,
        page: 1,
        pageSize: 20,
      );

      context.read<TodayMotorCubit>().getAllTodayMotor(
        subCatId: widget.subcat!,
        userId: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
        // تعديل الـ businessGate هنا
        businessGate: widget.subcat == 16 ? null : 'Sell',
      );

      context.read<SellCubit>().setCategory(widget.maincat!, widget.subcat!);
    }

    if (widget.scrollController != oldWidget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setupScrollListener();
      });
    }
  }

  Widget buildTabWithCounter(
    String tabName,
    int count, {
    required int tabIndex,
    required TabController? controller,
  }) {
    if (controller == null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Tab(child: Text(tabName))],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Tab(
          child: Builder(
            builder: (context) {
              return AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final isSelected = controller.index == tabIndex;

                  final textWidget = Text(
                    tabName,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  );

                  return isSelected
                      ? ShaderMask(
                          shaderCallback: (bounds) =>
                              GradientsManager.mainGoldGradient(
                                context,
                              ).createShader(bounds),
                          blendMode: BlendMode.srcIn,
                          child: textWidget,
                        )
                      : textWidget;
                },
              );
            },
          ),
        ),
      ],
    );
  }

  bool _isVideo(String path) {
    return path.toLowerCase().endsWith('.mp4') ||
        path.toLowerCase().endsWith('.mov') ||
        path.toLowerCase().endsWith('.avi');
  }

  bool get _hasAuthenticatedUser => uId != null && uId!.isNotEmpty;

  void _requireLoginOrRun(VoidCallback action) {
    if (_hasAuthenticatedUser) {
      action();
      return;
    }

    showNeedLoginSheet(context);
  }

  // Widget _buildReelMedia(BuildContext context, Reel reel, List<Reel> reels, int index) {
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) => FullScreenMediaScreenReels(
  //             allReels: reels,
  //             initialIndex: index,
  //           ),
  //         ),
  //       );
  //     },
  //     child: ReelVideoPlayer(
  //       videoUrl: "${ApiConstants.imageApi}${reel.reel.reelsPath}",
  //     ),
  //   );
  // }
  //
  Widget _buildReelCard(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9); // 9:16 aspect ratio (portrait)

    return SizedBox(
      height: cardHeight,
      width: screenWidth,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          children: [
            Positioned.fill(
              child: _buildReelMedia(context, reel, reels, index),
            ),
            Positioned(
              bottom: 5,
              left: 10,
              right: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ReusableBorderedImage(
                    imageUrl: "${ApiConstants.imageApi}${reel.user.imageCover}",
                    size: 25,
                    iccard: true,
                  ),

                  const SizedBox(width: 8),

                  // Scrollable Username
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        reel.user.userName,
                        style: TextStyles.font12White(context).copyWith(
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReelMedia(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    final String videoUrl = "${ApiConstants.imageApi}${reel.reel.reelsPath}";

    return FutureBuilder<Uint8List?>(
      future: _getThumbnailCached(videoUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        } else if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data == null) {
          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
              size: 40,
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              _requireLoginOrRun(() {
                Navigator.pushNamed(
                  context,
                  Routes.fullScreenMediaScreenReels,
                  arguments: {
                    'allReels': reels,
                    'userid': uId!,
                    'initialIndex': index,
                    'isprofile': false,
                    'subcat': widget.subcat,
                  },
                );
              });
            },
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          );
        }
      },
    );
  }

  void _navigateToAllTodayMotors(
    BuildContext context, {
    int? index,
    int? postId,
  }) {
    _requireLoginOrRun(() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: TodayMotorCubit.get(context),
            child: TodayMotorsScreen(
              // subcatid: widget.subcat == 16 ? 2 : widget.subcat!,
              subcatid: widget.subcat!,
              userid: uId ?? "09a063a2-af19-4929-b781-c8b123bb81fa",
              businessGate: widget.subcat == 16 ? null : 'Sell',
              initialPostId: postId ?? (index != null ? index : null),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildStoryCard(
    BuildContext context,
    Story story,
    List<Story> stories,
    int index,
  ) {
    // Calculate height based on screen width to maintain 9:16 aspect ratio
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9); // 9:16 aspect ratio (portrait)

    return SizedBox(
      height: cardHeight,
      width: screenWidth,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7), // الحواف المستديرة للكارد
        child: Stack(
          children: [
            // Media content - fills the entire card
            Positioned.fill(
              child: _buildStoryMedia(context, story, stories, index),
            ),

            // معلومات المستخدم
            Positioned(
              bottom: 5,
              left: 10,
              right: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ReusableBorderedImage(
                    imageUrl:
                        "${ApiConstants.imageApi}${story.user.imageCover}",
                    size: 25,
                    iccard: true,
                  ),

                  const SizedBox(width: 8),

                  // اسم المستخدم قابل للسكرول
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        story.user.userName,
                        style: TextStyles.font12White(context).copyWith(
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMotorCardWithFixedSize(
    BuildContext context,
    Post post,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth * (16 / 9);
    final cardWidth = screenWidth * 0.22;

    return GestureDetector(
      onTap: () => _requireLoginOrRun(
        () => _navigateToAllTodayMotors(context, postId: post.post?.id),
      ),
      child: SizedBox(
        height: cardHeight,
        width: cardWidth,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7), // ✅ حواف مستديرة للكارد
          child: Stack(
            children: [
              // ✅ صورة الغلاف
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl:
                      "${ApiConstants.imageApi}${post.post?.images?.first ?? ''}",
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: Colors.grey.shade200),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey,
                    child: const Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              // ✅ نوع السيارة
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 1.5.h,
                  ), // تقليل البادينغ
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(6), // حواف أقل قليلاً
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_car,
                        size: 10.sp, // تقليل حجم الأيقونة
                        color: Colors.white,
                      ),
                      SizedBox(width: 3.w), // تقليل المسافة
                      Text(
                        post.post?.carMake ?? S.of(context).motor,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.sp, // تقليل حجم الخط
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ✅ معلومات المستخدم
              Positioned(
                bottom: 5,
                left: 10,
                right: 10,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ReusableBorderedImage(
                      imageUrl:
                          "${ApiConstants.imageApi}${post.user?.imageLogo ?? ''}",
                      size: 25,
                      iccard: true,
                    ),

                    const SizedBox(width: 8),
                    // ✅ اسم المستخدم قابل للسكرول عند الطول الزائد
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          post.user?.userName ?? '',
                          style: TextStyles.font12White(context).copyWith(
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.8),
                                blurRadius: 6,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryMedia(
    BuildContext context,
    Story story,
    List<Story> stories,
    int index,
  ) {
    final hasImage =
        story.story.storyPaths != null && story.story.storyPaths!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        _requireLoginOrRun(() {
          Navigator.pushNamed(
            context,
            Routes.getAllStories,
            arguments: {
              'subcatid': widget.subcat!,
              'userid': uId,
              'initialStoryIndex': index,
              'initialStoryId': story.story.storyId,
              'businessGate': '',
            },
          );
        });
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: hasImage
            ? CachedNetworkImage(
                imageUrl:
                    "${ApiConstants.imageApi}${story.story.storyPaths![0]}",
                height: 300.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const Center(child: CupertinoActivityIndicator()),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.error, color: Colors.red),
              )
            : Container(
                height: 300.h,
                width: double.infinity,
                color: Colors.grey,
                child: const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> navigateToStories(
    BuildContext context, {
    required int subcatid,
    required String userid,
  }) async {
    Navigator.pushNamed(
      context,
      Routes.getAllStories,
      arguments: {'subcatid': subcatid, 'userid': userid},
    );
  }

  // الاستخدام من الواجهة

  @override
  Widget build(BuildContext context) {
    super.build(context);
    _refreshTopSectionIfNeeded();
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = mediaQuery.orientation == Orientation.portrait;
    bool isTablet = MediaQuery.of(context).size.shortestSide > 600;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _sellCubit),
        BlocProvider.value(value: _storiesCubit),
        BlocProvider.value(value: _reelsCubit),
        BlocProvider.value(value: _todayMotorCubit),
      ],
      child: Builder(
        builder: (context) {
          final cubit = SellCubit.get(context);
          return BlocBuilder<AppCubit, AppStates>(
            builder: (context, state) {
              _checkTabActivation(context);
              final isBottomBarVisible = AppCubit.get(
                context,
              ).isBottomBarVisible;
              return SafeArea(
                child: Scaffold(
                  body: Builder(
                    builder: (context) {
                      final headerWidget = Container(
                        margin: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                        decoration: BoxDecoration(
                          color: ColorsManager.softGold(
                            context,
                          ).withValues(alpha: 0.1),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.0.w,
                            vertical: 0.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5.0,
                                  horizontal: 10.0,
                                ),
                                child: Container(
                                  height: isPortrait
                                      ? (isTablet ? 30.h : 18.h)
                                      : (isTablet ? 100.h : 75.h),
                                  child: TabBar(
                                    controller: _storyTabcontroller,
                                    labelColor: ColorsManager.deepGold(context),
                                    isScrollable: false,
                                    indicatorSize: TabBarIndicatorSize.label,
                                    indicatorPadding: const EdgeInsets.all(0),
                                    padding: const EdgeInsets.all(0),
                                    dividerColor: Colors.transparent,
                                    indicatorColor: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                                    indicatorWeight: 0.2,
                                    unselectedLabelColor: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                                    labelStyle: isTablet
                                        ? (isPortrait
                                              ? TextStyles.font14BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 11.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                )
                                              : TextStyles.font10BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 8.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                ))
                                        : MediaQuery.of(context).size.width <=
                                              360
                                        ? TextStyles.font12BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w400,
                                          )
                                        : MediaQuery.of(context).size.width <=
                                              390
                                        ? TextStyles.font13BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w400,
                                          )
                                        : TextStyles.font15BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                    unselectedLabelStyle: isTablet
                                        ? (isPortrait
                                              ? TextStyles.font14BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 11.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                )
                                              : TextStyles.font10BlackBold(
                                                  context,
                                                ).copyWith(
                                                  fontSize: 8.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                ))
                                        : MediaQuery.of(context).size.width <=
                                              360
                                        ? TextStyles.font12BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w400,
                                          )
                                        : MediaQuery.of(context).size.width <=
                                              390
                                        ? TextStyles.font13BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w400,
                                          )
                                        : TextStyles.font15BlackBold(
                                            context,
                                          ).copyWith(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                    tabs: [
                                      BlocBuilder<
                                        AllStoriesCubit,
                                        AllStoriesState
                                      >(
                                        builder: (context, state) {
                                          int count = 0;
                                          if (state is StoriesLoaded) {
                                            count = state.stories.length;
                                          }
                                          return buildTabWithCounter(
                                            S.of(context).flashs,
                                            count,
                                            tabIndex: 0,
                                            controller: _storyTabcontroller,
                                          );
                                        },
                                      ),
                                      BlocBuilder<
                                        TodayMotorCubit,
                                        TodayMotorStates
                                      >(
                                        builder: (context, state) {
                                          int count = 0;
                                          if (state is TodayMotorLoaded) {
                                            count = state.posts.length;
                                          }
                                          return buildTabWithCounter(
                                            S.of(context).turbos,
                                            count,
                                            tabIndex: 1,
                                            controller: _storyTabcontroller,
                                          );
                                        },
                                      ),
                                      BlocBuilder<AllReelsCubit, AllReelsState>(
                                        builder: (context, state) {
                                          int count = 0;
                                          if (state is ReelsLoaded) {
                                            count = state.reels.length;
                                          }
                                          return buildTabWithCounter(
                                            S.of(context).trends,
                                            count,
                                            tabIndex: 2,
                                            controller: _storyTabcontroller,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: isPortrait
                                    ? (isTablet ? 140.h : 102.h)
                                    : (isTablet ? 240.h : 200.h),
                                child: TabBarView(
                                  controller: _storyTabcontroller,
                                  children: [
                                    // ── Flashs (Stories) tab ──────────────────────────────
                                    _KeepAliveTab(
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 4.0.w,
                                              vertical: 5.h,
                                            ),
                                            child: RotatedBox(
                                              quarterTurns: 3,
                                              child: Row(
                                                children: [
                                                  const Spacer(),
                                                  InkWell(
                                                    onTap: () {
                                                      if (uId != null &&
                                                          uId!.isNotEmpty)
                                                        Navigator.pushNamed(
                                                          context,
                                                          Routes.getAllStories,
                                                          arguments: {
                                                            'subcatid':
                                                                widget.subcat!,
                                                            'userid': uId,
                                                            // 'businessGate':
                                                            //     widget.subcat! ==
                                                            //         16
                                                            //     ? ''
                                                            // : 'Sell',
                                                            'businessGate': '',
                                                          },
                                                        );
                                                      if (!(uId != null &&
                                                          uId!.isNotEmpty))
                                                        showNeedLoginSheet(
                                                          context,
                                                        );
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            GradientsManager.mainGoldGradient(
                                                              context,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                ColorsManager.deepGold(
                                                                  context,
                                                                ).withValues(
                                                                  alpha: 0.3,
                                                                ),
                                                            spreadRadius: 2,
                                                            blurRadius: 4,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  0,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 4,
                                                          ),
                                                      child: Text(
                                                        S
                                                            .of(context)
                                                            .seeAllFlashs,
                                                        style: TextStyle(
                                                          fontSize: isPortrait
                                                              ? 10.sp
                                                              : 5.sp,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge
                                                                  ?.color,
                                                          shadows: [
                                                            Shadow(
                                                              blurRadius: 4.0,
                                                              color:
                                                                  ColorsManager.deepGold(
                                                                    context,
                                                                  ).withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    0,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                ],
                                              ),
                                            ),
                                          ),

                                          ///Stories
                                          Expanded(
                                            child: BlocBuilder<AllStoriesCubit, AllStoriesState>(
                                              builder: (context, state) {
                                                // ── SKELETON for stories strip ──
                                                if (state is StoriesLoading) {
                                                  return buildHorizontalStripSkeleton(
                                                    width: 80.w,
                                                    height: double.infinity,
                                                  );
                                                } else if (state
                                                    is StoriesLoaded) {
                                                  if (state.stories.isEmpty) {
                                                    return const SizedBox.shrink();
                                                  }

                                                  return ListView.builder(
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    itemCount:
                                                        state.stories.length,
                                                    itemBuilder: (context, index) {
                                                      final story =
                                                          state.stories[index];
                                                      return Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 5.0.w,
                                                              vertical: 1.0.h,
                                                            ),
                                                        child: Container(
                                                          height: 70.h,
                                                          width: 80.w,
                                                          decoration: BoxDecoration(
                                                            gradient:
                                                                GradientsManager.mainGoldGradient(
                                                                  context,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  20.0,
                                                                ),
                                                          ),
                                                          child:
                                                              _buildStoryCard(
                                                                context,
                                                                story,
                                                                state.stories,
                                                                index,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                } else if (state
                                                    is StoriesError) {
                                                  return Center(
                                                    child: Text(
                                                      S
                                                          .of(context)
                                                          .errorWithMessage(
                                                            state.message,
                                                          ),
                                                    ),
                                                  );
                                                } else {
                                                  return const SizedBox.shrink();
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // ── Turbos (TodayMotors) tab ──────────────────────────
                                    _KeepAliveTab(
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 4.0.w,
                                              vertical: 8.h,
                                            ),
                                            child: InkWell(
                                              onTap: uId == null
                                                  ? () => showNeedLoginSheet(
                                                      context,
                                                    )
                                                  : () =>
                                                        _navigateToAllTodayMotors(
                                                          context,
                                                        ),
                                              child: RotatedBox(
                                                quarterTurns: 3,
                                                child: Row(
                                                  children: [
                                                    const Spacer(),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            GradientsManager.mainGoldGradient(
                                                              context,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                ColorsManager.deepGold(
                                                                  context,
                                                                ).withValues(
                                                                  alpha: 0.3,
                                                                ),
                                                            spreadRadius: 2,
                                                            blurRadius: 4,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  0,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 4,
                                                          ),
                                                      child: Text(
                                                        S
                                                            .of(context)
                                                            .seeAllTurbos,
                                                        style: TextStyle(
                                                          fontSize: isPortrait
                                                              ? 9.sp
                                                              : 4.sp,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge
                                                                  ?.color,
                                                          shadows: [
                                                            Shadow(
                                                              blurRadius: 4.0,
                                                              color:
                                                                  ColorsManager.deepGold(
                                                                    context,
                                                                  ).withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    0,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: BlocBuilder<TodayMotorCubit, TodayMotorStates>(
                                              builder: (context, state) {
                                                // ── SKELETON for turbos strip ──
                                                if (state
                                                    is TodayMotorLoading) {
                                                  final screenWidth =
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width;
                                                  return buildHorizontalStripSkeleton(
                                                    width: screenWidth * 0.22,
                                                    height: double.infinity,
                                                    narrow: true,
                                                  );
                                                }
                                                if (state is TodayMotorLoaded) {
                                                  if (state.posts.isEmpty) {
                                                    return Center(
                                                      child: Text(
                                                        "",
                                                        style: TextStyle(
                                                          fontSize: 16.sp,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    );
                                                  }

                                                  final screenWidth =
                                                      MediaQuery.of(
                                                        context,
                                                      ).size.width;
                                                  final cardHeight =
                                                      screenWidth * (16 / 9);
                                                  final cardWidth =
                                                      screenWidth * 0.22;

                                                  return ListView.builder(
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    itemCount:
                                                        state.posts.length,
                                                    itemBuilder: (context, index) {
                                                      final reversedIndex =
                                                          state.posts.length -
                                                          1 -
                                                          index;
                                                      return Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 5.0.w,
                                                              vertical: 1.0.h,
                                                            ),
                                                        child: SizedBox(
                                                          height: cardHeight,
                                                          width: cardWidth,
                                                          child: buildMotorCardWithFixedSize(
                                                            context,
                                                            state
                                                                .posts[reversedIndex],
                                                            reversedIndex,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                } else {
                                                  return const SizedBox.shrink();
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // ── Trends (Reels) tab ────────────────────────────────
                                    _KeepAliveTab(
                                      child: Row(
                                        children: [
                                          //reels
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 4.0.w,
                                              vertical: 8.h,
                                            ),
                                            child: RotatedBox(
                                              quarterTurns: 3,
                                              child: Row(
                                                children: [
                                                  const Spacer(),
                                                  InkWell(
                                                    onTap: () {
                                                      if (uId != null &&
                                                          uId!.isNotEmpty)
                                                        Navigator.pushNamed(
                                                          context,
                                                          Routes.getAllReels,
                                                          arguments: {
                                                            'subcatid':
                                                                widget.subcat!,
                                                            // 'businessGate':
                                                            //     widget.subcat! ==
                                                            //         16
                                                            //     ? "Rental"
                                                            //     : 'Sell',
                                                            'businessGate':
                                                                null,
                                                            // 'subcatid':
                                                            //     widget.subcat! ==
                                                            //         16
                                                            //     ? 2
                                                            //     : widget
                                                            //           .subcat!,
                                                            'userid': uId,
                                                            // 'businessGate':
                                                            //     widget.subcat! ==
                                                            //         16
                                                            //     ? null
                                                            //     : 'Sell',
                                                          },
                                                        );
                                                      if (!(uId != null &&
                                                          uId!.isNotEmpty))
                                                        showNeedLoginSheet(
                                                          context,
                                                        );
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            GradientsManager.mainGoldGradient(
                                                              context,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                ColorsManager.deepGold(
                                                                  context,
                                                                ).withValues(
                                                                  alpha: 0.3,
                                                                ),
                                                            spreadRadius: 2,
                                                            blurRadius: 4,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  0,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 4,
                                                          ),
                                                      child: Text(
                                                        S
                                                            .of(context)
                                                            .seeAllTrends,
                                                        style: TextStyle(
                                                          fontSize: isPortrait
                                                              ? 10.sp
                                                              : 5.sp,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge
                                                                  ?.color,
                                                          shadows: [
                                                            Shadow(
                                                              blurRadius: 4.0,
                                                              color:
                                                                  ColorsManager.deepGold(
                                                                    context,
                                                                  ).withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    0,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                ],
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child: BlocBuilder<AllReelsCubit, AllReelsState>(
                                              builder: (context, state) {
                                                // ── SKELETON for reels strip ──
                                                if (state is ReelsLoading) {
                                                  return buildHorizontalStripSkeleton(
                                                    width: 80.w,
                                                    height: double.infinity,
                                                  );
                                                } else if (state
                                                    is ReelsLoaded) {
                                                  if (state.reels.isEmpty) {
                                                    return const SizedBox.shrink();
                                                  }

                                                  return ListView.builder(
                                                    key: const PageStorageKey(
                                                      'sell_trends_list',
                                                    ),
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    itemCount:
                                                        state.reels.length,
                                                    itemBuilder: (context, index) {
                                                      final reel =
                                                          state.reels[index];
                                                      return Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 5.0.w,
                                                              vertical: 1.0.h,
                                                            ),
                                                        child: Container(
                                                          height: 70.h,
                                                          width: 80.w,
                                                          decoration: BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  20.0,
                                                                ),
                                                          ),
                                                          child: _buildReelCard(
                                                            context,
                                                            reel,
                                                            state.reels,
                                                            index,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                } else if (state
                                                    is ReelsError) {
                                                  return Center(
                                                    child: Text(
                                                      S
                                                          .of(context)
                                                          .errorWithMessage(
                                                            state.message,
                                                          ),
                                                    ),
                                                  );
                                                } else {
                                                  return const SizedBox.shrink();
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ///////////////////////////////////////////////////////////////////////////
                                  ],
                                ),
                              ),
                              // --- Post Ads / Tweet Ads row ---
                              // FIX: replaced hardcoded Colors.black/Colors.grey with theme-aware colors
                              Container(
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 3.h,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      S.of(context).postAds,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                        color: showFullPosts
                                            ? Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.color
                                            : ColorsManager.gray(context),
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: () => setState(
                                            () => showFullPosts = true,
                                          ),
                                          child: Container(
                                            padding: EdgeInsets.all(2.w),
                                            decoration: BoxDecoration(
                                              color: !showFullPosts
                                                  ? ColorsManager.gray(context)
                                                  : Theme.of(
                                                      context,
                                                    ).primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            child: Icon(
                                              Icons.square,
                                              // color: Theme.of(context)
                                              //     .textTheme
                                              //     .bodyLarge
                                              //     ?.color,
                                              color: Colors.white,
                                              size: 20.sp,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        GestureDetector(
                                          onTap: () => setState(
                                            () => showFullPosts = false,
                                          ),
                                          child: Container(
                                            padding: EdgeInsets.all(2.w),
                                            decoration: BoxDecoration(
                                              color: showFullPosts
                                                  ? ColorsManager.gray(context)
                                                  : Theme.of(
                                                      context,
                                                    ).primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            child: Icon(
                                              Icons.menu,
                                              // color: Theme.of(context)
                                              //     .textTheme
                                              //     .bodyLarge
                                              //     ?.color,
                                              color: Colors.white,
                                              size: 20.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      S.of(context).tweetAds,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                        color: showFullPosts
                                            ? ColorsManager.gray(context)
                                            : Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // // ── Compare button ─────────────────────────────
                              // InkWell(
                              //   onTap: () => showCompareSheet(
                              //     context,
                              //     widget.subcat == 16 ? 'Rental' : 'Sell',
                              //   ),
                              //   borderRadius: BorderRadius.circular(8.r),
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //         horizontal: 8.w, vertical: 4.h),
                              //     decoration: BoxDecoration(
                              //       gradient:
                              //           GradientsManager.mainGoldGradient(
                              //               context),
                              //       borderRadius: BorderRadius.circular(8.r),
                              //       boxShadow: [
                              //         BoxShadow(
                              //           color: const Color(0xFFA67F62)
                              //               .withOpacity(0.25),
                              //           blurRadius: 6,
                              //           offset: const Offset(0, 2),
                              //         ),
                              //       ],
                              //     ),
                              //     child: Row(
                              //       mainAxisSize: MainAxisSize.min,
                              //       children: [
                              //         Icon(
                              //           Icons.compare_arrows_rounded,
                              //           color: Colors.black,
                              //           size: 16.sp,
                              //         ),
                              //         SizedBox(width: 4.w),
                              //         Text(
                              //           S.of(context).compare,
                              //           style: TextStyle(
                              //             fontSize: 12.sp,
                              //             fontWeight: FontWeight.w700,
                              //             color: Colors.black,
                              //             fontFamily: 'Jannah',
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      );
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (isBottomBarVisible)
                            const DamarotaAppBarfullLogo(),
                          Expanded(
                            child: Stack(
                              children: [
                                SellPostsListView(
                                  gate: widget.subcat == 16 ? 'Rental' : 'Sell',
                                  scrollController: widget.scrollController!,
                                  isCompact: !showFullPosts,
                                  maincat: widget.maincat!,
                                  subcat: widget.subcat!,
                                  onIndexChanged: (int index) {
                                    if (lastIndex == index) return;
                                    log("Index changed: $index");
                                    lastIndex = index;
                                    _lastIndexNotifier.value = index;
                                  },
                                  header: headerWidget,
                                ),
                                // ── Compare floating button ─────────────────────────────
                                // Positioned(
                                //   bottom: 80.h, // above the steering bottom bar
                                //   right: 16.w,
                                //   child: CompareFloatingButton(
                                //     businessGate:
                                //         widget.subcat == 16 ? 'Rental' : 'Sell',
                                //   ),
                                // ),

                                // Posts Counter Widget with Arrows
                                if (!AppCubit.get(context).isBottomBarVisible)
                                  Positioned(
                                    bottom: 20.h,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: BlocBuilder<SellCubit, MotorZoneState>(
                                        builder: (context, state) {
                                          final cubit = SellCubit.get(context);
                                          final postsToShow = cubit
                                              .getPostsToShow();
                                          final totalPosts = postsToShow.length;
                                          final isPortraitOrientation =
                                              MediaQuery.of(
                                                context,
                                              ).orientation ==
                                              Orientation.portrait;

                                          return ValueListenableBuilder<int>(
                                            valueListenable: _lastIndexNotifier,
                                            builder: (context, currentIndex, _) {
                                              final currentPost =
                                                  totalPosts == 0
                                                  ? 0
                                                  : (currentIndex + 1).clamp(
                                                      1,
                                                      totalPosts,
                                                    );

                                              return Container(
                                                height: 30.h,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.6),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        5.r,
                                                      ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    GestureDetector(
                                                      onTap: currentIndex > 0
                                                          ? () {
                                                              cubit
                                                                  .setManualScroll(
                                                                    true,
                                                                  );
                                                              final nextIndex =
                                                                  currentIndex -
                                                                  1;
                                                              lastIndex =
                                                                  nextIndex;
                                                              _lastIndexNotifier
                                                                      .value =
                                                                  nextIndex;
                                                              cubit
                                                                  .scrollToIndex(
                                                                    nextIndex,
                                                                  );
                                                              Future.delayed(
                                                                const Duration(
                                                                  milliseconds:
                                                                      300,
                                                                ),
                                                                () {
                                                                  cubit
                                                                      .setManualScroll(
                                                                        false,
                                                                      );
                                                                },
                                                              );
                                                            }
                                                          : null,
                                                      child: SvgPicture.asset(
                                                        'assets/images/svg_icons/upp.svg',
                                                        width:
                                                            isPortraitOrientation
                                                            ? 30.w
                                                            : 55.w,
                                                        height:
                                                            isPortraitOrientation
                                                            ? 30.h
                                                            : 55.h,
                                                        colorFilter:
                                                            ColorFilter.mode(
                                                              currentIndex > 0
                                                                  ? Colors.white
                                                                  : ColorsManager.deepGold(
                                                                      context,
                                                                    ),
                                                              BlendMode.srcIn,
                                                            ),
                                                      ),
                                                    ),
                                                    Text.rich(
                                                      TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                '$currentPost',
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Digital7',
                                                              color:
                                                                  ColorsManager.deepGold(
                                                                    context,
                                                                  ),
                                                              fontSize:
                                                                  isPortraitOrientation
                                                                  ? 12.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              letterSpacing: 1,
                                                            ),
                                                          ),
                                                          const TextSpan(
                                                            text: ':',
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text: '$totalPosts',
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Digital7',
                                                              color:
                                                                  Colors.white,
                                                              fontSize:
                                                                  isPortraitOrientation
                                                                  ? 12.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              letterSpacing: 1,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap:
                                                          currentIndex <
                                                              totalPosts - 1
                                                          ? () {
                                                              cubit
                                                                  .setManualScroll(
                                                                    true,
                                                                  );
                                                              final nextIndex =
                                                                  currentIndex +
                                                                  1;
                                                              lastIndex =
                                                                  nextIndex;
                                                              _lastIndexNotifier
                                                                      .value =
                                                                  nextIndex;
                                                              cubit
                                                                  .scrollToIndex(
                                                                    nextIndex,
                                                                  );
                                                              Future.delayed(
                                                                const Duration(
                                                                  milliseconds:
                                                                      300,
                                                                ),
                                                                () {
                                                                  cubit
                                                                      .setManualScroll(
                                                                        false,
                                                                      );
                                                                },
                                                              );
                                                            }
                                                          : null,
                                                      child: SvgPicture.asset(
                                                        'assets/images/svg_icons/Downs.svg',
                                                        width:
                                                            isPortraitOrientation
                                                            ? 30.w
                                                            : 55.w,
                                                        height:
                                                            isPortraitOrientation
                                                            ? 30.h
                                                            : 55.h,
                                                        colorFilter: ColorFilter.mode(
                                                          currentIndex <
                                                                  totalPosts - 1
                                                              ? Colors.white
                                                              : ColorsManager.deepGold(
                                                                  context,
                                                                ),
                                                          BlendMode.srcIn,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// class SellPostsListView extends StatelessWidget {
//   final String gate;
//   final Function(int) onIndexChanged;
//   final bool isCompact; // new parameter
//   final ScrollController scrollController;
//   final int maincat;
//   final int subcat;
//   final Widget? header;

//   const SellPostsListView({
//     super.key,
//     required this.gate,
//     required this.onIndexChanged,
//     required this.scrollController,
//     required this.maincat,
//     required this.subcat,
//     this.isCompact = false,
//     this.header,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<SellCubit, MotorZoneState>(
//       builder: (context, state) {
//         final cubit = SellCubit.get(context);
//         final postsToShow = cubit.getPostsToShow();

//         // ── SKELETON for the posts list while initially loading ──
//         if (state is MotorZoneGetAllPostsLoadingState && postsToShow.isEmpty) {
//           return ListView.builder(
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: header != null ? 4 : 3,
//             itemBuilder: (context, index) {
//               if (header != null && index == 0) return header!;
//               return buildPostCardSkeleton(context);
//             },
//           );
//         }

//         if (postsToShow.isEmpty) {
//           return Center(child: Text(S.of(context).noPostsAvailable));
//         }

//         return CustomRefreshIndicator(
//           onRefresh: () async {
//             await SellCubit.get(context).refreshPosts();
//           },
//           builder: (context, child, controller) {
//             return Stack(
//               alignment: Alignment.topCenter,
//               children: [
//                 if (controller.value > 0)
//                   Positioned(
//                     top: 20,
//                     child: Transform.rotate(
//                       angle: controller.value * 6.3,
//                       child: Image.asset(
//                         'assets/images/Refresh  png (1).png',
//                         width: 45,
//                         height: 45,
//                       ),
//                     ),
//                   ),
//                 Transform.translate(
//                   offset: Offset(0, controller.value * 80),
//                   child: child,
//                 ),
//               ],
//             );
//           },
//           child: NotificationListener<ScrollNotification>(
//             onNotification: (ScrollNotification scrollInfo) {
//               // ✅ تحميل المزيد عند الوصول لنهاية القائمة
//               if (scrollInfo.metrics.pixels >=
//                   scrollInfo.metrics.maxScrollExtent * 0.8) {
//                 final cubit = SellCubit.get(context);
//                 if (cubit.hasMorePosts(
//                       mainCategoryId: maincat,
//                       subCategoryId: subcat,
//                       businessGate: gate,
//                     ) &&
//                     !cubit.isLoadingMore) {
//                   cubit.loadMorePosts(
//                     mainCategoryId: maincat,
//                     subCategoryId: subcat,
//                     businessGate: gate,
//                   );
//                 }
//               }
//               return false;
//             },
//             child: ListView.separated(
//               separatorBuilder: (context, index) {
//                 return Container(
//                   height: 12.0,
//                   color: ColorsManager.lightGray(context),
//                 );
//               },
//               scrollCacheExtent: ScrollCacheExtent.pixels(1000),
//               controller: scrollController,
//               addAutomaticKeepAlives: false,
//               physics: const BouncingScrollPhysics(),
//               itemCount:
//                   postsToShow.length +
//                   (cubit.isLoadingMore ? 1 : 0) +
//                   (header != null ? 1 : 0),
//               itemBuilder: (context, index) {
//                 if (header != null && index == 0) return header!;
//                 final adjustedIndex = header != null ? index - 1 : index;

//                 // ✅ عرض loading indicator في النهاية عند التحميل
//                 if (adjustedIndex == postsToShow.length &&
//                     cubit.isLoadingMore) {
//                   return const Padding(
//                     padding: EdgeInsets.all(16.0),
//                     child: Center(child: CupertinoActivityIndicator()),
//                   );
//                 }

//                 if (adjustedIndex >= postsToShow.length) {
//                   return const SizedBox.shrink();
//                 }

//                 return isCompact
//                     ? PostViewCompact(
//                         index: adjustedIndex,
//                         listLenth: postsToShow.length,
//                         postModel: postsToShow[adjustedIndex],
//                         postsToShow: postsToShow,
//                         onIndexChanged: onIndexChanged,
//                       )
//                     : BlocProvider(
//                         create: (_) => PostThumbnailCubit(dio),
//                         child: PostView(
//                           index: adjustedIndex,
//                           listLenth: postsToShow.length,
//                           postModel: postsToShow[adjustedIndex],
//                           postsToShow: postsToShow,
//                           onIndexChanged: onIndexChanged,
//                         ),
//                       );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// ✅ FIX للـ Follow icon في صفحة الرينت:
// المشكلة كانت إن SellPostsListView مش بتعمل initializeFromPosts
// للـ FollowCubit بعد ما البوستات تتحمل، عكس MotorZoneScreen اللي
// بتعملها في BlocListener على MotorZoneGetAllPostsSuccessState.
//
// الحل: في SellPostsListView builder، بعد ما نجيب postsToShow،
// نعمل initializeFromPosts لو uId موجود.
//
// ✅ ده كود SellPostsListView المتعدل بس — باقي sell_screen.dart
// فضل زي ما هو بدون تغيير.

class SellPostsListView extends StatelessWidget {
  final String gate;
  final Function(int) onIndexChanged;
  final bool isCompact;
  final ScrollController scrollController;
  final int maincat;
  final int subcat;
  final Widget? header;

  const SellPostsListView({
    super.key,
    required this.gate,
    required this.onIndexChanged,
    required this.scrollController,
    required this.maincat,
    required this.subcat,
    this.isCompact = false,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SellCubit, MotorZoneState>(
      builder: (context, state) {
        final cubit = SellCubit.get(context);
        final postsToShow = cubit.getPostsToShow();

        // ✅ FIX: نعمل initialize للـ FollowCubit بعد ما البوستات تتحمل
        // عشان أيقونة الفولو تظهر صح في صفحة الرينت.
        // بنحطها هنا (مش في initState) عشان بتتنادى كل ما البوستات
        // تتحدث أو تتحمل من الـ API.
        if (postsToShow.isNotEmpty && uId != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.read<FollowCubit>().initializeFromPosts(
                postsToShow,
                uId!,
              );
            }
          });
        }

        // ── SKELETON for the posts list while initially loading ──
        if (state is MotorZoneGetAllPostsLoadingState && postsToShow.isEmpty) {
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: header != null ? 4 : 3,
            itemBuilder: (context, index) {
              if (header != null && index == 0) return header!;
              return buildPostCardSkeleton(context);
            },
          );
        }

        if (postsToShow.isEmpty) {
          return Center(child: Text(S.of(context).noPostsAvailable));
        }

        return CustomRefreshIndicator(
          onRefresh: () async {
            await SellCubit.get(context).refreshPosts();
          },
          builder: (context, child, controller) {
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                if (controller.value > 0)
                  Positioned(
                    top: 20,
                    child: Transform.rotate(
                      angle: controller.value * 6.3,
                      child: Image.asset(
                        'assets/images/Refresh  png (1).png',
                        width: 45,
                        height: 45,
                      ),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(0, controller.value * 80),
                  child: child,
                ),
              ],
            );
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent * 0.8) {
                final cubit = SellCubit.get(context);
                if (cubit.hasMorePosts(
                      mainCategoryId: maincat,
                      subCategoryId: subcat,
                      businessGate: gate,
                    ) &&
                    !cubit.isLoadingMore) {
                  cubit.loadMorePosts(
                    mainCategoryId: maincat,
                    subCategoryId: subcat,
                    businessGate: gate,
                  );
                }
              }
              return false;
            },
            child: ListView.separated(
              separatorBuilder: (context, index) {
                return Container(
                  height: 12.0,
                  color: ColorsManager.lightGray(context),
                );
              },
              scrollCacheExtent: ScrollCacheExtent.pixels(1000),
              controller: scrollController,
              addAutomaticKeepAlives: false,
              physics: const BouncingScrollPhysics(),
              itemCount:
                  postsToShow.length +
                  (cubit.isLoadingMore ? 1 : 0) +
                  (header != null ? 1 : 0),
              itemBuilder: (context, index) {
                if (header != null && index == 0) return header!;
                final adjustedIndex = header != null ? index - 1 : index;

                if (adjustedIndex == postsToShow.length &&
                    cubit.isLoadingMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CupertinoActivityIndicator()),
                  );
                }

                if (adjustedIndex >= postsToShow.length) {
                  return const SizedBox.shrink();
                }

                return isCompact
                    ? PostViewCompact(
                        index: adjustedIndex,
                        listLenth: postsToShow.length,
                        postModel: postsToShow[adjustedIndex],
                        postsToShow: postsToShow,
                        onIndexChanged: onIndexChanged,
                      )
                    : BlocProvider(
                        create: (_) => PostThumbnailCubit(dio),
                        child: PostView(
                          index: adjustedIndex,
                          listLenth: postsToShow.length,
                          postModel: postsToShow[adjustedIndex],
                          postsToShow: postsToShow,
                          onIndexChanged: onIndexChanged,
                        ),
                      );
              },
            ),
          ),
        );
      },
    );
  }
}

class _KeepAliveTab extends StatefulWidget {
  final Widget child;

  const _KeepAliveTab({required this.child});

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
