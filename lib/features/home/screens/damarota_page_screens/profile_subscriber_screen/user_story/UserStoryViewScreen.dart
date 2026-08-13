import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:story_view/controller/story_controller.dart';
import 'package:story_view/widgets/story_view.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../../core/theming/colors.dart';
import '../../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../../follow/follow_cuibt.dart';
import '../../../../../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../../../../../share/build_story_footer.dart';
import '../../../../../share/expandabletextt.dart';
import '../../../../../share/share_dialog.dart';
import '../../../../../stories/cuibt/stories_cuibt.dart';
import '../../../../../stories/cuibt/stories_state.dart';
import '../../../../../stories/model/stories_model.dart';

import 'package:story_view/story_view.dart';

class UserStoryViewScreen extends StatefulWidget {
  final String userId;
  final int? initialStoryIndex;
  final int? initialStoryId;
  final bool? isvisitor;

  const UserStoryViewScreen({
    super.key,
    required this.userId,
    this.initialStoryIndex,
    this.initialStoryId,
    this.isvisitor = false,
  });

  @override
  State<UserStoryViewScreen> createState() => _UserStoryViewScreenState();
}

class _UserStoryViewScreenState extends State<UserStoryViewScreen> {
  late List<Story> stories;
  late final PageController _pageController;
  bool _ispageControllerReady = false;
  bool _hasJumpedToInitial = false;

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

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = StoriesCubit(Dio());
        cubit.fetchStories(widget.userId);
        return cubit;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocConsumer<StoriesCubit, StoriesState>(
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
              // بدون setState حتى لا يعيد بناء واجهة القصة
              // فقط تعديل القيمة داخليًا بدون trigger للـ build
            }
          },
          builder: (context, state) {
            if (state is StoriesLoading) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [CircularProgressIndicator()],
                  ),
                ),
              );
            } else if (state is StoriesLoaded && state.stories.isNotEmpty) {
              final stories = state.stories;
              context.read<LikeReelStoryCubit>().initializeFromServer(stories);
              context.read<FollowCubit>().initializeFromStories(stories, uId!);

              if (!_hasJumpedToInitial && widget.initialStoryId != null) {
                final idx = stories.indexWhere(
                  (s) => s.story.storyId == widget.initialStoryId,
                );
                if (idx != -1) {
                  _hasJumpedToInitial = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_pageController.hasClients) {
                      _pageController.jumpToPage(idx);
                    }
                  });
                }
              }

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  return _UserStoryItemScreen(
                    story: stories[index],
                    allStories: stories,
                    index: index,
                    pageController: _pageController,
                    isvisitor: widget.isvisitor!,
                  );
                },
              );
            } else if (state is StoriesError) {
              return Center(child: Text("Error: ${state.message}"));
            } else {
              return const Center(child: Text("No stories available."));
            }
          },
        ),
      ),
    );
  }
}

class _UserStoryItemScreen extends StatefulWidget {
  final Story story;
  final List<Story> allStories;
  final int index;
  final PageController pageController;
  final bool isvisitor;

  const _UserStoryItemScreen({
    Key? key,
    required this.story,
    required this.allStories,
    required this.index,
    required this.pageController,
    required this.isvisitor,
  }) : super(key: key);

  @override
  State<_UserStoryItemScreen> createState() => _UserStoryItemScreenState();
}

class _UserStoryItemScreenState extends State<_UserStoryItemScreen> {
  late final StoryController _storyController;
  bool _isTitleExpanded = false;
  bool _showSeeMore = false;
  late TextPainter _textPainter;
  bool _isControllerReady = false;
  late int localViewCount;
  bool hasViewed = false;

  String timeAgo(String createdAt) {
    print("createdAt: $createdAt");
    DateTime dateTime = DateTime.parse(createdAt);
    // Subtract 4 hours from the dateTime
    dateTime = dateTime.subtract(const Duration(hours: -4));
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 1) {
      return '${difference.inDays}d';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes}m';
    } else {
      return 'Just now';
    }
  }

  @override
  void initState() {
    super.initState();
    localViewCount = widget.story.story.viewCount;
    _storyController = StoryController();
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

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait =
        mediaQuery.orientation ==
        Orientation.portrait; // هل الشاشة في وضع عمودي؟
    bool isLandscape = mediaQuery.orientation == Orientation.landscape;
    if (!_isControllerReady) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.green),
              SizedBox(height: 16),
              Text(
                "جاري تحميل القصة...",
                style: TextStyle(color: Colors.black),
              ),
            ],
          ),
        ),
      );
    }

    final images = widget.story.story.storyPaths ?? [];

    return Stack(
      fit: StackFit.expand,
      children: [
        // --- Content ---
        StoryView(
          controller: _storyController,
          storyItems: images
              .map(
                (path) => StoryItem.pageImage(
                  url: "${ApiConstants.imageApi}$path",
                  controller: _storyController,
                  imageFit: BoxFit.contain,
                ),
              )
              .toList(),
          onStoryShow: (storyItem, index) {
            if (!hasViewed && widget.isvisitor) {
              hasViewed = true; // ✅ اضبط مباشرة هنا لمنع التكرار

              context.read<StoriesCubit>().viewStory(
                widget.story.story.storyId,
                uId!,
              );

              // لا حاجة إلى setState هنا ما دمت ستحدث الـ viewCount داخليًا
              localViewCount += 1;
            }

            print("عرض القصة رقم: $index");
          },
          onComplete: () {
            // Auto scrolling disabled - user must manually swipe to next story
            // if (widget.index < widget.allStories.length - 1) {
            //   widget.pageController.animateToPage(
            //     widget.index + 1,
            //     duration: const Duration(milliseconds: 300),
            //     curve: Curves.easeIn,
            //   );
            // }
          },
          progressPosition: ProgressPosition.none,
          repeat: false,
          inline: false,
        ),

        // --- Back Button ---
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
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: Colors.white,
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8.w),
                    if (widget.isvisitor) ...[
                      ReusableBorderedImage(
                        imageUrl:
                            "${ApiConstants.imageApi}${widget.story.user.imageCover}",
                        size: 35,
                      ),
                      // Container(
                      //   width: 32.w,
                      //   height: 32.h,
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.circular(5),
                      //   ),
                      //   child: ClipRRect(
                      //     borderRadius: BorderRadius.circular(5),
                      //     child: CachedNetworkImage(
                      //       imageUrl: "${ApiConstants.imageApi}${widget.story.user.imageCover}",
                      //       fit: BoxFit.cover,
                      //       placeholder: (_, __) => const CupertinoActivityIndicator(),
                      //       errorWidget: (_, __, ___) => const Icon(Icons.error),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width / 3,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Text(
                                    "${widget.story.user.userName},sjngdnfgndflkjngkujdfngkljndfgjunb",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.5),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (widget.story.user.isVerified)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                  ),
                                  child: const Icon(
                                    Icons.verified,
                                    size: 18,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                            ],
                          ),

                          // Row(
                          //   children: [
                          //     Text(
                          //       widget.story.user.userName,
                          //       style: TextStyle(
                          //         color: Colors.white,
                          //         fontSize: 14.sp,
                          //         fontWeight: FontWeight.bold,
                          //         shadows: [
                          //           Shadow(
                          //             color: Colors.black.withOpacity(0.5),
                          //             blurRadius: 4,
                          //             offset: Offset(0, 1),
                          //           ),
                          //         ],
                          //       ),
                          //     ),
                          //     if (widget.story.user.isVerified)
                          //       Padding(
                          //         padding: EdgeInsets.symmetric(horizontal: 6.w),
                          //         child: const Icon(
                          //           Icons.verified,
                          //           size: 18,
                          //           color: Colors.blueAccent,
                          //         ),
                          //       )
                          //
                          //   ],
                          // ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Text(
                                timeAgo(
                                  widget.story.story.createdAt.toString(),
                                ),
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
                                    ? "${localViewCount}"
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
                  ],
                ),
                if (uId != widget.story.user.userId && widget.isvisitor)
                  BlocBuilder<FollowCubit, Map<String, FollowState>>(
                    builder: (context, state) {
                      final followState = state[widget.story.user.userId];

                      if (followState == null) {
                        return const SizedBox(); // يمكنك وضع شابتون هنا إن كنت ما زلت تحمل البيانات
                      }
                      return TextButton(
                        onPressed: () async {
                          final isCurrentlyFollowing = followState.isFollowing;

                          await context.read<FollowCubit>().toggleFollow(
                            uId!,
                            widget.story.user.userId,
                          );
                          Constants.showToast(
                            msg: isCurrentlyFollowing
                                ? 'You have unfollowed @${widget.story.user.userName}'
                                : 'You are now following @${widget.story.user.userName}',
                            duration: Duration(seconds: 1),
                          );
                        },
                        child: Text(
                          followState.isFollowing ? "" : "Follow",
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),

        // Positioned(
        //   top: MediaQuery.of(context).padding.top,
        //   left: 16.w,
        //   child: IconButton(
        //     icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        //     color: Colors.white,
        //     onPressed: Navigator.of(context).pop,
        //   ),
        // ),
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

        //--- Interaction Icons Footer ---
        StoryFooterWidget(story: widget.story, uId: uId!),
      ],
    );
  }
}
