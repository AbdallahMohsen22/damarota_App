import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_cuibt.dart';
import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../core/helpers/post_image_saver.dart';
import '../../core/networking/api_constants.dart';
import '../../core/routing/routes.dart';
import '../../core/services/reel_cache_service.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/widgets/reusableborderedimage.dart';
import '../follow/follow_cuibt.dart';
import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../reels/model/reels_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../share/build_reel_footer.dart';
import '../share/expandabletextt.dart';
import '../share/reel_placeholder_widget.dart';

class FullScreenMediaScreenReels extends StatefulWidget {
  final List<Reel> allReels;
  final int? initialIndex;
  final bool isprofile;
  final int subcat;

  const FullScreenMediaScreenReels({
    super.key,
    required this.allReels,
    this.initialIndex,
    this.isprofile = false,
    required this.subcat,
  });

  @override
  State<FullScreenMediaScreenReels> createState() =>
      _FullScreenMediaScreenReelsState();
}

class _FullScreenMediaScreenReelsState
    extends State<FullScreenMediaScreenReels> {
  late PageController _pageController;
  late ValueNotifier<int> _currentReelNotifier;
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, bool> _hasEnded = {};
  final Set<int> _listenersAdded = {};
  bool _isAutoScrolling = false;
  final Set<int> _viewedReels = {};
  late Dio _dio;

  @override
  void initState() {
    super.initState();
    _dio = Dio();
    final initialIndex = widget.initialIndex ?? 0;
    _currentReelNotifier = ValueNotifier(initialIndex);
    _pageController = PageController(initialPage: initialIndex);

    Future.microtask(() async {
      context.read<LikeReelStoryCubit>().initializeFromReels(widget.allReels);
      await _initializeAndPlay(initialIndex);
      if (!mounted) return;
      _maybeCountView(initialIndex);
      _prefetchController(initialIndex + 1);
      _prefetchController(initialIndex - 1);
    });
  }

  Future<void> _initializeAndPlay(int index) async {
    if (!_controllers.containsKey(index)) {
      await _createController(index);
    }
    if (!mounted) return;
    _pauseAllExcept(index);

    if (_controllers[index] != null &&
        _controllers[index]!.value.isInitialized) {
      _controllers[index]!.play();
    }
    setState(() {});
  }

  Future<void> _createController(int index) async {
    if (index < 0 || index >= widget.allReels.length) return;

    final reel = widget.allReels[index];
    final videoUrl = "${ApiConstants.imageApi}${reel.reel.reelsPath}";

    VideoPlayerController controller;
    try {
      final cachedFile = await ReelCacheService.getVideoFile(videoUrl);
      controller = VideoPlayerController.file(cachedFile);
    } catch (_) {
      // لو الكاش فشل لأي سبب (مساحة تخزين، مشكلة شبكة أثناء التحميل)،
      // نرجع للـ streaming العادي بدل ما نوقف التشغيل تمامًا
      controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    }

    await controller.initialize();
    controller.setLooping(false);
    _hasEnded[index] = false;

    if (!_listenersAdded.contains(index)) {
      controller.addListener(() {
        if (!controller.value.isInitialized || _hasEnded[index] == true) return;

        final position = controller.value.position;
        final duration = controller.value.duration;

        if (_currentReelNotifier.value == index &&
            duration.inMilliseconds > 0 &&
            position.inMilliseconds >= duration.inMilliseconds * 0.98) {
          _hasEnded[index] = true;
        }
      });
      _listenersAdded.add(index);
    }

    _controllers[index] = controller;
  }

  void _pauseAllExcept(int index) {
    for (var entry in _controllers.entries) {
      if (entry.key != index &&
          entry.value.value.isInitialized &&
          entry.value.value.isPlaying) {
        entry.value.pause();
      }
    }
  }

  void _prefetchController(int index) {
    if (index < 0 ||
        index >= widget.allReels.length ||
        _controllers.containsKey(index))
      return;
    _createController(index);
  }

  void _disposeController(int index) {
    if (_controllers.containsKey(index)) {
      _controllers[index]?.dispose();
      _controllers.remove(index);
      _hasEnded.remove(index);
      _listenersAdded.remove(index);
    }
  }

  void _goToNextPage() {
    if (_isAutoScrolling) return;

    final nextIndex = _currentReelNotifier.value + 1;
    if (nextIndex < widget.allReels.length) {
      _isAutoScrolling = true;
      _pageController
          .animateToPage(
            nextIndex,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          )
          .then((_) {
            if (!mounted) return;
            _isAutoScrolling = false;
          });
    }
  }

  void _onPageChanged(int index) async {
    _currentReelNotifier.value = index;

    await _initializeAndPlay(index);
    if (!mounted) return;
    _prefetchController(index + 1);
    _prefetchController(index - 1);

    _disposeController(index + 2);
    _disposeController(index - 2);

    final reel = widget.allReels[index];
    final storyId = reel.reel.storyId;

    if (!_viewedReels.contains(storyId)) {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        if (_currentReelNotifier.value == index) {
          _incrementViewCount(reel);
        }
      });
    }
  }

  void _maybeCountView(int index) {
    final reel = widget.allReels[index];
    final storyId = reel.reel.storyId;

    if (!_viewedReels.contains(storyId)) {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        if (_currentReelNotifier.value == index) {
          _incrementViewCount(reel);
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentReelNotifier.dispose();
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  Future<void> _incrementViewCount(Reel reel) async {
    final storyId = reel.reel.storyId;
    final viewerId = uId!;
    if (_viewedReels.contains(storyId)) return;
    _viewedReels.add(storyId);

    try {
      final url = "${ApiConstants.apiBaseUrl}LikeOnStories/ViewStory";
      final formData = FormData.fromMap({
        'storyId': storyId.toString(),
        'viewerId': viewerId,
      });

      final response = await _dio.post(
        url,
        data: formData,
        options: Options(headers: {'accept': 'text/plain'}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        context.read<AllReelsCubit>().updateReelViewCount(
          storyId,
          reel.reel.viewCount! + 1,
        );
      }
    } catch (e) {
      print("❌ Error incrementing view count: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragStart: (_) {},
        onVerticalDragUpdate: (details) {},
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! > 500) {
            Navigator.pop(context);
          }
        },
        child: PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          physics: const BouncingScrollPhysics(),
          itemCount: widget.allReels.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            return ReelsItem(
              key: ValueKey(widget.allReels[index].reel.storyId),
              reel: widget.allReels[index],
              reelIndex: index,
              controller: _controllers[index],
              currentIndexNotifier: _currentReelNotifier,
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ReelsItem — single reel card inside the vertical PageView
// ─────────────────────────────────────────────────────────────────────────────
class ReelsItem extends StatelessWidget {
  final Reel reel;
  final int reelIndex;
  final VideoPlayerController? controller;
  final ValueNotifier<int> currentIndexNotifier;

  const ReelsItem({
    super.key,
    required this.reel,
    required this.reelIndex,
    required this.controller,
    required this.currentIndexNotifier,
  });

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return GestureDetector(
      onTap: () {
        if (controller!.value.isPlaying) {
          controller!.pause();
        } else {
          controller!.play();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Video player ──────────────────────────────────────────────
          FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: controller!.value.size.width,
              height: controller!.value.size.height,
              child: VideoPlayer(controller!),
            ),
          ),

          // ── 2. Header: back button + user info + follow ──────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top,
                left: 16.w,
                right: 16.w,
                bottom: 8.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: back + avatar + name
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 4.w),
                      GestureDetector(
                        onTap: () {
                          controller?.pause();
                          if (uId != reel.user.userId) {
                            Navigator.pushNamed(
                              context,
                              Routes.visitedProfileScreen,
                              arguments: {
                                'visitorId': uId!,
                                'profileUserId': reel.user.userId,
                                'profileusername': reel.user.userName,
                              },
                            );
                          } else {
                            Constants.showToast(
                              msg:
                                  "you can manage your profile from the settings",
                            );
                          }
                        },
                        child: ReusableBorderedImage(
                          imageUrl:
                              "${ApiConstants.imageApi}${reel.user.imageCover}",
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
                                  if (uId != reel.user.userId) {
                                    Navigator.pushNamed(
                                      context,
                                      Routes.visitedProfileScreen,
                                      arguments: {
                                        'visitorId': uId!,
                                        'profileUserId': reel.user.userId,
                                        'profileusername': reel.user.userName,
                                      },
                                    );
                                  } else {
                                    Constants.showToast(
                                      msg:
                                          "you can manage your profile from the settings",
                                    );
                                  }
                                },
                                child: Text(
                                  reel.user.userName ?? "",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (reel.user.isVerified)
                                GestureDetector(
                                  onTap: () {
                                    if (uId != reel.user.userId) {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.visitedProfileScreen,
                                        arguments: {
                                          'visitorId': uId!,
                                          'profileUserId': reel.user.userId,
                                          'profileusername': reel.user.userName,
                                        },
                                      );
                                    } else {
                                      Constants.showToast(
                                        msg:
                                            "you can manage your profile from the settings",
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
                                timeAgo(reel.reel.createdAt.toString()),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.sp,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Image.asset(
                                'assets/images/time.png',
                                width: 14.w,
                                height: 14.w,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                reel.reel.viewCount! < 1000
                                    ? "${reel.reel.viewCount!}"
                                    : "${(reel.reel.viewCount! / 1000).toStringAsFixed(1)}k",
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
                                reel.user.city,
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

                  // Right: Follow button
                  if (uId != reel.user.userId)
                    BlocBuilder<FollowCubit, Map<String, FollowState>>(
                      builder: (context, state) {
                        final followState = state[reel.user.userId];
                        if (followState == null) return const SizedBox();

                        return TextButton(
                          onPressed: () async {
                            final isCurrentlyFollowing =
                                followState.isFollowing;
                            await context.read<FollowCubit>().toggleFollow(
                              uId!,
                              reel.user.userId,
                            );
                            Constants.showToast(
                              msg: isCurrentlyFollowing
                                  ? 'You have unfollowed @${reel.user.userName}'
                                  : 'You are now following @${reel.user.userName}',
                              duration: const Duration(seconds: 1),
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

          // ── 3. Download button ───────────────────────────────────────────
          // Positioned below the header row so it doesn't clash with Follow.
          // Tapping downloads the actual video file to the gallery.
          Positioned(
            top: MediaQuery.of(context).padding.top + 70.h,
            right: 16.w,
            child: GestureDetector(
              onTap: () async {
                final videoUrl =
                    '${ApiConstants.imageApi}${reel.reel.reelsPath}';
                await PostImageSaver.saveVideoFromUrl(
                  videoUrl,
                  'trend_${reel.reel.storyId}',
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

          // ── 4. Story text ────────────────────────────────────────────────
          Positioned(
            bottom: 50.h,
            left: 30,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ExpandableText(text: reel.reel.storyText),
            ),
          ),

          // ── 5. Footer interaction icons ──────────────────────────────────
          Positioned(
            bottom: 15.h,
            left: 0,
            right: 0,
            child: ReelFooterWidget(uId: uId!, reel: reel, isprofile: true),
          ),

          // ── 6. Video progress bar ────────────────────────────────────────
          Positioned(
            bottom: 5,
            left: 16.w,
            right: 16.w,
            child: SizedBox(
              height: 4.h,
              child: VideoProgressIndicator(
                controller!,
                allowScrubbing: true,
                padding: EdgeInsets.zero,
                colors: VideoProgressColors(
                  playedColor: ColorsManager.deepGold(context),
                  backgroundColor: Colors.grey,
                  bufferedColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
}
