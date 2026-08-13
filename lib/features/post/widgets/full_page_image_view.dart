// ignore_for_file: must_be_immutable
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/grid/post_grid_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theming/colors.dart';
import '../../../generated/l10n.dart';
import 'alerts/make_feature_alert.dart';

class FullPagePostView extends StatefulWidget {
  FullPagePostView({required this.postModel, super.key});
  Post postModel;

  @override
  State<FullPagePostView> createState() => _FullPagePostViewState();
}

class _FullPagePostViewState extends State<FullPagePostView> {
  int activeIndex = 0;
  late PageController _carouselController;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController();
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  void showExpandedView(BuildContext context, int initialIndex) {
    final images = widget.postModel.post!.images ?? [];
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter dialogSetState) {
            final dialogController = PageController(initialPage: initialIndex);
            int currentExpandedIndex = initialIndex;
            final screenSize = MediaQuery.of(context).size;
            final isLandscape = screenSize.width > screenSize.height;

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: screenSize.width,
                  height: isLandscape
                      ? screenSize.height
                      : screenSize.width * 0.65,
                  color: Colors.black.withValues(alpha: 0.8),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: isLandscape
                            ? screenSize.height
                            : screenSize.width * 0.65,
                        width: screenSize.width,
                        child: PageView.builder(
                          controller: dialogController,
                          itemCount: images.length,
                          onPageChanged: (index) {
                            dialogSetState(() {
                              currentExpandedIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final imageUrl =
                                "${ApiConstants.imageApi}${images[index]}";
                            return Center(
                              child: InteractiveViewer(
                                panEnabled: true,
                                minScale: 0.5,
                                maxScale: 4.0,
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  height: isLandscape
                                      ? screenSize.height
                                      : screenSize.width * 0.65,
                                  width: screenSize.width,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => const Center(
                                    child: CupertinoActivityIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error_outline),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 20,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: AnimatedSmoothIndicator(
                            activeIndex: currentExpandedIndex,
                            count: images.length,
                            effect: ScrollingDotsEffect(
                              dotHeight: 8.0,
                              dotWidth: 8.0,
                              activeDotColor: ColorsManager.deepGold(context),
                              dotColor: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String calculateElapsedTime(BuildContext context, Duration timeElapsed) {
    int seconds = timeElapsed.inSeconds;
    int minutes = timeElapsed.inMinutes;
    int hours = timeElapsed.inHours;
    int days = timeElapsed.inDays;

    if (seconds < 60)
      return seconds == 1
          ? S.of(context).elapsedOneSecond
          : S.of(context).elapsedSeconds(seconds);
    if (minutes < 60)
      return minutes == 1
          ? S.of(context).elapsedOneMinute
          : S.of(context).elapsedMinutes(minutes);
    if (hours < 24)
      return hours == 1
          ? S.of(context).elapsedOneHour
          : S.of(context).elapsedHours(hours);
    return days == 1
        ? S.of(context).elapsedOneDay
        : S.of(context).elapsedDays(days);
  }

  @override
  Widget build(BuildContext context) {
    var post = widget.postModel.post!;
    String postTimestamp = post.createdAt!.toString();
    DateTime postTime = DateTime.parse(postTimestamp);
    Duration timeElapsed = DateTime.now().difference(postTime);
    String elapsedTime = calculateElapsedTime(context, timeElapsed);
    final images = post.images ?? [];
    final imageCount = images.length;
    var isrent = post.isRent;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;
    final double carouselHeight = isTablet
        ? screenWidth * 0.55
        : screenWidth * 0.65;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (imageCount > 0)
          Stack(
            children: [
              CarouselSlider.builder(
                itemCount: imageCount,
                itemBuilder: (context, index, realIndex) {
                  final imageUrl = "${ApiConstants.imageApi}${images[index]}";

                  final imageWidget = ClipRRect(
                    borderRadius: BorderRadius.circular(0.r),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      height: carouselHeight,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error_outline),
                      placeholder: (context, url) =>
                          const Center(child: CupertinoActivityIndicator()),
                    ),
                  );

                  // ✅ NEW: أول صورة بس بتتعكس أفقيًا لما اللغة عربي، عشان تماشي
                  // اتجاه القراءة RTL — نفس المنطق المطبق في PostImages بالظبط.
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
                      // Use scaffold background color so it respects dark/light mode
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: Stack(
                        children: [
                          Positioned.fill(child: displayWidget),
                          // Container(color: Colors.grey.withOpacity(0.3)),
                        ],
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: carouselHeight,
                  initialPage: activeIndex,
                  viewportFraction: 1,
                  enableInfiniteScroll: true,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 3),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  onPageChanged: (index, reason) {
                    setState(() => activeIndex = index);
                  },
                ),
              ),
              Positioned(
                bottom: 5.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: AnimatedSmoothIndicator(
                      activeIndex: activeIndex,
                      count: imageCount,
                      effect: ScrollingDotsEffect(
                        dotHeight: 8.0,
                        dotWidth: 8.0,
                        activeDotColor: ColorsManager.gray(context),
                        dotColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

        // خصائص البوست (المربعات 12)
        Container(
          width: double.infinity,
          // decoration: BoxDecoration(
          //   color: Theme.of(context).brightness == Brightness.light? Colors.grey.withOpacity(0.1): Colors.transparent,
          // ),
          child: Column(
            children: [
              GridPostView(postModel: widget.postModel, isrent: isrent),

              // Featured and metadata info
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.remove_red_eye,
                          color: ColorsManager.darkBlue(context),
                          size: 20.r,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          '${post.countView}',
                          style: TextStyle(
                            color: ColorsManager.darkBlue(context),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                    if (uId == widget.postModel.user!.id!)
                      Padding(
                        padding: EdgeInsets.only(left: 15.w, top: 5.h),
                        child: GestureDetector(
                          onTap: () {
                            post.feature!
                                ? Constants.showToast(
                                    msg: S.of(context).postAlreadyFeatured,
                                  )
                                : showFeatureDialog(
                                    context: context,
                                    postId: post.id!,
                                  );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // SvgPicture.asset(
                              //   'assets/images/svg_icons/star.svg',
                              //   height: 24.h,
                              //   colorFilter: ColorFilter.mode(
                              //     post.feature! ? Colors.yellow :  ColorsManager.darkBlue(context),
                              //     BlendMode.srcIn,
                              //   ),
                              // ),
                              Image.asset(
                                'assets/images/feature_post.png',
                                height: 14.h,
                                width: 14.w,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                S.of(context).featuredBadge,
                                style: TextStyle(
                                  color: ColorsManager.darkBlue(context),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Text(
                      elapsedTime,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ColorsManager.darkBlue(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Featured Star
        SizedBox(height: 5.h),
      ],
    );
  }
}
