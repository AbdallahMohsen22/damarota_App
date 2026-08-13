// ignore_for_file: must_be_immutable
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/grid/post_grid_view.dart';
import 'package:damarota_new/features/post/widgets/post_details_grid.dart';
import 'package:damarota_new/features/post/widgets/post_im_diloge.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../cubit/post_thumbnail_cubit.dart';
import 'thumbnail_cached_image.dart';

class PostImages extends StatefulWidget {
  PostImages({
    required this.postModel,
    super.key,
    this.isPreview = false,
    this.showGridView = false,
    this.onShowGridViewChanged,
  });
  Post postModel;
  bool? isPreview;
  bool showGridView;
  final ValueChanged<bool>? onShowGridViewChanged;

  @override
  State<PostImages> createState() => _PostImagesState();
}

class _PostImagesState extends State<PostImages> {
  int activeIndex = 0;
  bool isExpanded = false;
  late PageController _carouselController;
  late PageController _expandedController;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController();
    _expandedController = PageController();
  }

  @override
  void dispose() {
    _carouselController.dispose();
    _expandedController.dispose();
    super.dispose();
  }

  void showExpandedView(BuildContext context, int initialIndex) {
    final images = widget.postModel.post!.images ?? [];
    PageController _pageController = PageController(initialPage: initialIndex);
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;

    if (isLandscape) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PostImDiloge(
            images: images,
            initialIndex: initialIndex,
            isPreview: widget.isPreview ?? false,
          ),
        ),
      );
    } else {
      showDialog(
        context: context,
        barrierColor: Colors.black87,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Stack(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height,
                  width: double.infinity,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      if (mounted && activeIndex != index) {
                        Future.microtask(() {
                          if (mounted) {
                            setState(() {
                              activeIndex = index;
                            });
                          }
                        });
                      }
                    },
                    itemBuilder: (context, index) {
                      final imagePath = images[index];
                      final isPreview = widget.isPreview ?? false;
                      final isLocalFile =
                          isPreview && File(imagePath).existsSync();
                      return Center(
                        child: InteractiveViewer(
                          panEnabled: true,
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: isPreview
                              ? (isLocalFile
                                    ? Image.file(
                                        File(imagePath),
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                      )
                                    : CachedNetworkImage(
                                        imageUrl:
                                            "${ApiConstants.imageApi}$imagePath",
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                        fadeInDuration: Duration.zero,
                                        placeholder: (context, url) =>
                                            const Center(
                                              child:
                                                  CupertinoActivityIndicator(),
                                            ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.white,
                                            ),
                                      ))
                              : CachedNetworkImage(
                                  imageUrl:
                                      "${ApiConstants.imageApi}$imagePath",
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                  fadeInDuration: Duration.zero,
                                  placeholder: (context, url) => const Center(
                                    child: CupertinoActivityIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.white,
                                      ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  String calculateElapsedTime(BuildContext context, Duration timeElapsed) {
    int seconds = timeElapsed.inSeconds;
    int minutes = timeElapsed.inMinutes;
    int hours = timeElapsed.inHours;
    int days = timeElapsed.inDays;

    if (hours < 0) {
      hours = 0;
    }

    if (seconds < 60) {
      return S.of(context).elapsedJustNow;
    } else if (minutes < 60) {
      return minutes == 1
          ? S.of(context).elapsedOneMinute
          : S.of(context).elapsedMinutes(minutes);
    } else if (hours < 24) {
      return hours == 1
          ? S.of(context).elapsedOneHour
          : S.of(context).elapsedHours(hours);
    } else {
      return days == 1
          ? S.of(context).elapsedOneDay
          : S.of(context).elapsedDays(days);
    }
  }

  @override
  Widget build(BuildContext context) {
    var post = widget.postModel.post!;
    String postTimestamp = post.createdAt!.toString();
    DateTime postTime = DateTime.parse(postTimestamp);
    postTime = postTime.add(const Duration(hours: 3));
    DateTime currentTime = DateTime.now();
    Duration timeElapsed = currentTime.difference(postTime);
    String elapsedTime = calculateElapsedTime(context, timeElapsed);
    var isrent = post.isRent;

    final images = post.images ?? [];
    final imageCount = images.length;

    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = mediaQuery.orientation == Orientation.portrait;
    final screenWidth = mediaQuery.size.width;
    final isTablet = mediaQuery.size.shortestSide > 600;
    final double carouselHeight = isPortrait
        ? (isTablet ? screenWidth * 0.55 : screenWidth * 0.65)
        : (isTablet ? screenWidth * 0.45 : screenWidth * 0.5);

    // ✅ FIX: theme-aware card background for carousel items
    final cardColor = Theme.of(context).scaffoldBackgroundColor;

    return VisibilityDetector(
      key: Key('post-${widget.postModel.post!.id}'),
      onVisibilityChanged: (visibilityInfo) {
        if (visibilityInfo.visibleFraction < 0.5 && widget.showGridView) {
          widget.onShowGridViewChanged?.call(false);
        }
      },
      child: Stack(
        children: [
          if (imageCount > 0)
            CarouselSlider.builder(
              itemCount: imageCount,
              itemBuilder: (context, index, realIndex) {
                final imagePath = images[index];
                final isPreview = widget.isPreview ?? false;

                // Resolve thumbnail for this index
                final postId = widget.postModel.post!.id;
                final thumbnailList = postId != null
                    ? context.read<PostThumbnailCubit>().thumbnailsFor(postId)
                    : null;
                final thumbnailPath =
                    (thumbnailList != null && index < thumbnailList.length)
                    ? thumbnailList[index]
                    : null;

                final fullUrl = '${ApiConstants.imageApi}$imagePath';
                final thumbUrl = thumbnailPath != null
                    ? '${ApiConstants.imageApi}$thumbnailPath'
                    : fullUrl;

                final imageWidget = isPreview
                    ? (File(imagePath).existsSync()
                          ? Image.file(
                              File(imagePath),
                              height: carouselHeight,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : ThumbnailCachedImage(
                              fullUrl: fullUrl,
                              thumbnailUrl: thumbUrl,
                              height: carouselHeight,
                            ))
                    : ThumbnailCachedImage(
                        fullUrl: fullUrl,
                        thumbnailUrl: thumbUrl,
                        height: carouselHeight,
                      );

                // ✅ NEW: أول صورة بس بتتعكس أفقيًا لما اللغة عربي، عشان تماشي
                // اتجاه القراءة RTL. باقي الصور في الكاروسيل سايبينها زي ما هي.
                final isArabic =
                    Directionality.of(context) == TextDirection.rtl;
                final displayWidget = (index == 0 && isArabic)
                    ? Transform.flip(flipX: true, child: imageWidget)
                    : imageWidget;

                return GestureDetector(
                  onTap: () => showExpandedView(context, index),
                  child: Container(
                    height: carouselHeight,
                    width: double.infinity,
                    color: cardColor,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(0.r),
                      child: displayWidget,
                    ),
                  ),
                );
              },
              options: CarouselOptions(
                height: carouselHeight,
                initialPage: activeIndex,
                viewportFraction: 1,
                enableInfiniteScroll: true,
                autoPlay: false,
                autoPlayInterval: const Duration(seconds: 3),
                autoPlayCurve: Curves.fastOutSlowIn,
                onPageChanged: (index, reason) {
                  if (mounted && activeIndex != index) {
                    Future.microtask(() {
                      if (mounted) {
                        setState(() => activeIndex = index);
                      }
                    });
                  }
                },
              ),
            ),
          if (widget.showGridView)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 35.h,
              child: IgnorePointer(
                child: GridPostView(
                  postModel: widget.postModel,
                  isrent: isrent,
                ),
              ),
            ),
          if (widget.showGridView)
            Positioned(
              bottom: 14.h,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: PostDetailsGrid(
                  postModel: widget.postModel,
                  showOnlyTiles: true,
                ),
              ),
            ),
          if (imageCount > 0)
            Positioned(
              bottom: 5.h,
              left: 0,
              right: 0,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── "See Details" / "Hide Details" button ──────────
                    // GestureDetector(
                    //   onTap: () {
                    //     widget.onShowGridViewChanged
                    //         ?.call(!widget.showGridView);
                    //   },
                    //   child: Container(
                    //     padding: EdgeInsets.symmetric(
                    //         horizontal: 10.w, vertical: 5.h),
                    //     decoration: BoxDecoration(
                    //       color: Colors.black.withOpacity(0.55),
                    //       borderRadius: BorderRadius.circular(6.r),
                    //       border: Border.all(
                    //         color: Colors.white.withOpacity(0.3),
                    //         width: 0.5,
                    //       ),
                    //     ),
                    //     child: Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         Text(
                    //           widget.showGridView
                    //               ? 'Hide Details'
                    //               : 'See Details',
                    //           style: TextStyle(
                    //             fontSize: 10.sp,
                    //             fontWeight: FontWeight.bold,
                    //             color: Colors.white,
                    //             shadows: const [
                    //               Shadow(
                    //                 color: Colors.black,
                    //                 blurRadius: 4,
                    //                 offset: Offset(0, 1),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //         SizedBox(width: 4.w),
                    //         Icon(
                    //           widget.showGridView
                    //               ? Icons.visibility_off
                    //               : Icons.visibility,
                    //           color: Colors.white,
                    //           size: 14.w,
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    SizedBox(width: 8.w),
                    AnimatedSmoothIndicator(
                      activeIndex: activeIndex,
                      count: imageCount,
                      effect: ScrollingDotsEffect(
                        dotHeight: 10.0,
                        dotWidth: 10.0,
                        activeDotColor: ColorsManager.gray(context),
                        dotColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          uId == widget.postModel.user!.id! && post.feature == true
              ? Positioned(
                  top: 10.h,
                  left: 0.w,
                  child: GestureDetector(
                    onTap: () {
                      Constants.showToast(msg: 'Post Already Featured');
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/feature_post.png',
                            height: 14.h,
                            width: 14.w,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            'Featured',
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          Positioned(
            bottom: 0.h,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 3.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.remove_red_eye,
                        color: Colors.white,
                        size: 12.w,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${post.countView}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          shadows: const [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    elapsedTime,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      shadows: const [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
