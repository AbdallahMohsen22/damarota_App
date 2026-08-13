import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import '../../core/helpers/post_image_saver.dart';
import '../../generated/assets.dart';

import 'package:story_view/story_view.dart';
import '../../core/networking/api_constants.dart';
import '../../core/widgets/reusableborderedimage.dart';
import '../../features/stories/model/stories_model.dart';
import '../../features/follow/follow_cuibt.dart';
import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../share/build_story_footer.dart';
import '../share/expandabletextt.dart';
import 'cuibt/all_stories_cuibt.dart';
import 'cuibt/all_stories_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class AllStoriesScreen extends StatefulWidget {
  final int subcatid;
  final String? userid;
  final int? initialStoryIndex;
  final int? initialStoryId;
  final String businessGate;

  const AllStoriesScreen({
    super.key,
    required this.subcatid,
    required this.userid,
    this.initialStoryIndex,
    this.initialStoryId,
    required this.businessGate,
  });

  @override
  State<AllStoriesScreen> createState() => _AllStoriesScreenState();
}

class _AllStoriesScreenState extends State<AllStoriesScreen> {
  late List<Story> stories;
  late final PageController _pageController;
  bool _ispageControllerReady = false;
  bool _isSortedByNewest = true;
  bool _jumpedToInitialStory = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.initialStoryIndex ?? 0,
    );
    Future.delayed(Duration.zero, () {
      if (mounted) {
        setState(() {
          _ispageControllerReady = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void sortStoriesByDate(List<Story> stories) {
    stories.sort((a, b) {
      DateTime dateA = a.story.createdAt;
      DateTime dateB = b.story.createdAt;
      return _isSortedByNewest
          ? dateB.compareTo(dateA)
          : dateA.compareTo(dateB);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AllStoriesCubit(Dio())
        ..fetchStories(
          catId: widget.subcatid,
          gate: widget.businessGate,
          pageSize: 1000,
        ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: BlocConsumer<AllStoriesCubit, AllStoriesState>(
          listenWhen: (previous, current) => current is StoryViewed,
          buildWhen: (previous, current) =>
              current is StoriesLoading ||
              current is StoriesLoaded ||
              current is StoriesError,
          listener: (context, state) {
            if (state is StoryViewed) {
              final index = stories.indexWhere(
                (s) => s.story.storyId == state.storyId,
              );
              if (index != -1) {
                stories[index] = stories[index].copyWith(
                  story: stories[index].story.copyWith(
                    viewCount: state.newViewCount,
                  ),
                );
              }
            }
          },
          builder: (context, state) {
            if (state is StoriesLoading) {
              return Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                body: Center(child: CircularProgressIndicator()),
              );
            } else if (state is StoriesError) {
              return Center(child: Text(state.message));
            } else if (state is StoriesLoaded) {
              stories = state.stories;
              if (stories.isEmpty) {
                return Scaffold(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  appBar: AppBar(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    titleSpacing: 0,
                    title: Text(
                      S.of(context).flashs,
                      style: TextStyles.font15BlackBold(context),
                    ),
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new),
                      onPressed: () => Navigator.pop(context),
                    ),
                    actions: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isSortedByNewest = !_isSortedByNewest;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFD2B095),
                                Color(0xFFB49076),
                                Color(0xFFA67F62),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isSortedByNewest
                                    ? S.of(context).sortNewest
                                    : S.of(context).sortOldest,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Image.asset(
                                Assets.imagesSort,
                                height: 20,
                                width: 20,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                      horizontalSpace(8),
                    ],
                  ),
                  // body: Center(
                  //   child: Text(
                  //     S.of(context).noFlashsFound,
                  //     style: TextStyle(
                  //       fontSize: 16.sp,
                  //       color: Theme.of(context).textTheme.bodyLarge?.color,
                  //       fontWeight: FontWeight.bold,
                  //     ),
                  //   ),
                  // ),
                );
              } else {
                context.read<LikeReelStoryCubit>().initializeFromServer(
                  stories,
                );
                context.read<FollowCubit>().initializeFromStories(
                  stories,
                  uId!,
                );

                if (widget.initialStoryIndex != null &&
                    !_jumpedToInitialStory) {
                  _jumpedToInitialStory = true;
                  if (widget.initialStoryId != null) {
                    final foundIndex = stories.indexWhere(
                      (s) => s.story.storyId == widget.initialStoryId,
                    );
                    if (foundIndex != -1 &&
                        foundIndex != widget.initialStoryIndex) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_pageController.hasClients) {
                          _pageController.jumpToPage(foundIndex);
                        }
                      });
                    }
                  }
                }

                // Grid gallery view (no initial index)
                if (widget.initialStoryIndex == null) {
                  List<Story> sortedStories = [...stories];
                  sortStoriesByDate(sortedStories);

                  return Scaffold(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    appBar: AppBar(
                      backgroundColor: Theme.of(
                        context,
                      ).scaffoldBackgroundColor,
                      titleSpacing: 0,
                      title: Text(
                        S.of(context).flashs,
                        style: TextStyles.font15BlackBold(context),
                      ),
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () => Navigator.pop(context),
                      ),
                      actions: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isSortedByNewest = !_isSortedByNewest;
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(right: 8.w),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFD2B095),
                                  Color(0xFFB49076),
                                  Color(0xFFA67F62),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _isSortedByNewest
                                      ? S.of(context).sortNewest
                                      : S.of(context).sortOldest,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Image.asset(
                                  Assets.imagesSort,
                                  height: 20,
                                  width: 20,
                                  color: Colors.black,
                                ),
                              ],
                            ),
                          ),
                        ),
                        horizontalSpace(8),
                      ],
                    ),
                    body: GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 0,
                            mainAxisSpacing: 0,
                          ),
                      itemCount: sortedStories.length,
                      itemBuilder: (context, index) {
                        return _buildStoryCard(
                          context,
                          sortedStories[index],
                          sortedStories,
                          index,
                        );
                      },
                    ),
                  );
                }

                // PageView with specific story
                return PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: stories.length,
                  itemBuilder: (context, index) {
                    return StoryItemScreen(
                      story: stories[index],
                      allStories: stories,
                      index: index,
                      pageController: _pageController,
                    );
                  },
                );
              }
            } else {
              return Center(child: Text(S.of(context).noDataAvailable));
            }
          },
        ),
      ),
    );
  }

  Widget _buildStoryCard(
    BuildContext context,
    Story story,
    List<Story> stories,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth / 3;
    final cardHeight = cardWidth / 0.5625;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.getAllStories,
          arguments: {
            'subcatid': widget.subcatid,
            'userid': widget.userid,
            'initialStoryIndex': index,
            'initialStoryId': story.story.storyId,
            'businessGate': widget.businessGate,
          },
        );
      },
      child: Container(
        height: cardHeight,
        width: cardWidth,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFFA67F62).withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: _buildStoryMedia(context, story)),
            // bottom gradient scrim
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // user info
            Positioned(
              bottom: 5,
              left: 6,
              right: 6,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ReusableBorderedImage(
                    imageUrl:
                        "${ApiConstants.imageApi}${story.user.imageCover}",
                    size: 22,
                    iccard: true,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      story.user.userName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildStoryMedia(BuildContext context, Story story) {
    final firstImage = story.story.storyPaths?.isNotEmpty == true
        ? story.story.storyPaths![0]
        : '';

    if (firstImage.isEmpty) {
      return Container(
        color: Colors.grey,
        child: const Center(
          child: Icon(Icons.broken_image, size: 40, color: Colors.white),
        ),
      );
    }

    return ClipRRect(
      child: CachedNetworkImage(
        imageUrl: "${ApiConstants.imageApi}$firstImage",
        height: 300.h,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) =>
            const Center(child: CupertinoActivityIndicator()),
        errorWidget: (context, url, error) =>
            const Icon(Icons.error, color: Colors.red),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// StoryItemScreen — full-screen vertical swipe story viewer
// ─────────────────────────────────────────────────────────────────────────────
class StoryItemScreen extends StatefulWidget {
  final Story story;
  final List<Story> allStories;
  final int index;
  final PageController pageController;

  const StoryItemScreen({
    super.key,
    required this.story,
    required this.allStories,
    required this.index,
    required this.pageController,
  });

  @override
  State<StoryItemScreen> createState() => _StoryItemScreenState();
}

class _StoryItemScreenState extends State<StoryItemScreen> {
  late final StoryController _storyController;
  bool _isTitleExpanded = false;
  bool _showSeeMore = false;
  late TextPainter _textPainter;
  bool _isControllerReady = false;
  bool hasViewed = false;
  late int localViewCount;

  // ── Track current image index for accurate download ──────────────────────
  int _currentImageIndex = 0;

  // ✅ FIX: storyItems تتبنى مرة واحدة بس في initState، مش في كل build()
  // ده اللي كان بيسبب الفليكرينج - كل setState كان بيولّد StoryItem objects
  // جديدة فتتحمل الصور تاني من الكاش.
  late final List<StoryItem> _storyItems;

  @override
  void initState() {
    super.initState();
    localViewCount = widget.story.story.viewCount;
    _storyController = StoryController();

    final images = widget.story.story.storyPaths ?? [];
    _storyItems = images
        .map(
          (path) => StoryItem.pageImage(
            url: "${ApiConstants.imageApi}$path",
            controller: _storyController,
            imageFit: BoxFit.contain,
          ),
        )
        .toList();

    Future.delayed(Duration.zero, () {
      if (mounted) {
        setState(() {
          _isControllerReady = true;
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfTextOverflows();
    });
  }

  // ✅ FIX: أي setState بينفذ رد فعل لـ callback من story_view (زي onStoryShow)
  // لازم يتأجل لحد ما الـ frame الحالي يخلص، عشان منضربش
  // "'!_dirty': is not true" assertion لو الـ callback اتنادى وسط الـ build.
  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(fn);
    });
  }

  void _checkIfTextOverflows() {
    final maxWidth = MediaQuery.of(context).size.width - 32;
    _textPainter = TextPainter(
      text: TextSpan(
        text: widget.story.story.storyText,
        style: const TextStyle(color: Colors.orange),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    );
    _textPainter.layout(maxWidth: maxWidth);
    setState(() {
      _showSeeMore = _textPainter.didExceedMaxLines;
    });
  }

  void _toggleTitleExpansion() {
    setState(() {
      _isTitleExpanded = !_isTitleExpanded;
      if (!_isTitleExpanded) _checkIfTextOverflows();
    });
  }

  String timeAgo(String createdAt) {
    DateTime dateTime = DateTime.parse(createdAt);
    dateTime = dateTime.subtract(const Duration(hours: -4));
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 1) return '${difference.inDays}d';
    if (difference.inHours >= 1) return '${difference.inHours}h';
    if (difference.inMinutes >= 1) return '${difference.inMinutes}m';
    return 'Just now';
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isControllerReady) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: ColorsManager.deepGold(context),
          ),
        ),
      );
    }

    final images = widget.story.story.storyPaths ?? [];

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── 1. Story Content ───────────────────────────────────────────────
        StoryView(
          controller: _storyController,
          // ✅ استخدام الـ list المخزّنة بدل ما تتبنى من جديد كل build
          storyItems: _storyItems,
          onStoryShow: (storyItem, index) {
            // Track which image is currently visible for accurate download
            // ✅ مؤجّلة عشان متضربش أثناء الـ build
            _safeSetState(() {
              _currentImageIndex = index;
            });

            if (!hasViewed) {
              hasViewed = true;

              // ✅ مؤجّلة كمان لحد ما الـ frame يخلص
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                context.read<AllStoriesCubit>().viewStory(
                  widget.story.story.storyId,
                  uId!,
                );
              });

              localViewCount += 1;
            }
          },
          onComplete: () {},
          progressPosition: ProgressPosition.none,
          repeat: false,
          inline: false,
        ),

        // ── 2. Header with user info ───────────────────────────────────────
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top,
              left: 16.w,
              right: 16.w,
              bottom: 8.h,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.7),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side: back button + user info
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () {
                        if (uId != widget.story.user.userId) {
                          Navigator.pushNamed(
                            context,
                            Routes.visitedProfileScreen,
                            arguments: {
                              'visitorId': uId!,
                              'profileUserId': widget.story.user.userId,
                              'profileusername': widget.story.user.userName,
                            },
                          );
                        } else {
                          Constants.showToast(
                            msg: S.of(context).manageProfileFromSettings,
                          );
                        }
                      },
                      child: ReusableBorderedImage(
                        imageUrl:
                            "${ApiConstants.imageApi}${widget.story.user.imageCover}",
                        size: 35,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (uId != widget.story.user.userId) {
                                  Navigator.pushNamed(
                                    context,
                                    Routes.visitedProfileScreen,
                                    arguments: {
                                      'visitorId': uId!,
                                      'profileUserId': widget.story.user.userId,
                                      'profileusername':
                                          widget.story.user.userName,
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
                              child: Text(
                                widget.story.user.userName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.5,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (widget.story.user.isVerified)
                              GestureDetector(
                                onTap: () {
                                  if (uId != widget.story.user.userId) {
                                    Navigator.pushNamed(
                                      context,
                                      Routes.visitedProfileScreen,
                                      arguments: {
                                        'visitorId': uId!,
                                        'profileUserId':
                                            widget.story.user.userId,
                                        'profileusername':
                                            widget.story.user.userName,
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
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.w,
                                  ),
                                  child: Image.asset(
                                    'assets/images/T.png',
                                    height: 12.h,
                                    width: 12.w,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            Text(
                              timeAgo(widget.story.story.createdAt.toString()),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Image.asset(
                              'assets/images/time.png',
                              width: 14.w,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              localViewCount < 1000
                                  ? "$localViewCount"
                                  : "${(localViewCount / 1000).toStringAsFixed(1)}k",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.remove_red_eye,
                              size: 12.sp,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              widget.story.user.city,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.location_on,
                              size: 12.sp,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),

                // Right side: Follow button
                if (uId != widget.story.user.userId)
                  BlocBuilder<FollowCubit, Map<String, FollowState>>(
                    builder: (context, state) {
                      final followState = state[widget.story.user.userId];
                      if (followState == null) return const SizedBox();
                      return TextButton(
                        onPressed: () async {
                          final isCurrentlyFollowing = followState.isFollowing;
                          await context.read<FollowCubit>().toggleFollow(
                            uId!,
                            widget.story.user.userId,
                          );
                          Constants.showToast(
                            msg: isCurrentlyFollowing
                                ? S
                                      .of(context)
                                      .youHaveUnfollowedUser(
                                        widget.story.user.userName,
                                      )
                                : S
                                      .of(context)
                                      .youAreNowFollowingUser(
                                        widget.story.user.userName,
                                      ),
                            duration: const Duration(seconds: 1),
                          );
                        },
                        child: Text(
                          followState.isFollowing ? "" : S.of(context).follow,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),

        // ── 3. Download button ─────────────────────────────────────────────
        // Placed below the header so it doesn't overlap with the back button.
        // Uses _currentImageIndex to always save the image currently on screen.
        Positioned(
          top: MediaQuery.of(context).padding.top + 60.h,
          right: 16.w,
          child: GestureDetector(
            onTap: () async {
              if (images.isEmpty) return;
              final imagePath = images[_currentImageIndex];
              final imageUrl = '${ApiConstants.imageApi}$imagePath';
              await PostImageSaver.saveImageFromUrl(
                imageUrl,
                'flash_${widget.story.story.storyId}_img$_currentImageIndex',
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.download_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),

        // ── 4. Story title text ────────────────────────────────────────────
        Positioned(
          bottom: 50.h,
          left: 30.w,
          right: 10.w,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ExpandableText(text: widget.story.story.storyText),
            ),
          ),
        ),

        // ── 5. Progress bar ────────────────────────────────────────────────
        Positioned(
          bottom: 5,
          left: 16.w,
          right: 16.w,
          child: SizedBox(
            height: 4.h,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.story.story.storyId),
              duration: const Duration(seconds: 3),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.grey,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorsManager.deepGold(context),
                ),
              ),
            ),
          ),
        ),

        // ── 6. Footer interaction icons ────────────────────────────────────
        StoryFooterWidget(story: widget.story, uId: uId!),
      ],
    );
  }
}
