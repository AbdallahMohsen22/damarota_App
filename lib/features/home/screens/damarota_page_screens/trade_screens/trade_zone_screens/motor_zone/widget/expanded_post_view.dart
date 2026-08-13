// ignore_for_file: must_be_immutable
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../../../../../core/networking/api_constants.dart';
import '../../../../../../../../core/theming/colors.dart';
import '../../../../../../../../core/theming/styles.dart';
import '../../../../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../../../../../generated/l10n.dart';
import '../../../../../../../post/cubit/post_thumbnail_cubit.dart';
import '../../../../../../../post/model/post_model.dart';
import '../../../../../../../post/widgets/car_detailes.dart';
import '../../../../../../../post/widgets/money_details/acction_used.dart';
import '../../../../../../../post/widgets/money_details/rental_price.dart';
import '../../../../../../../post/widgets/money_details/sell_damage.dart';
import '../../../../../../../post/widgets/money_details/sell_new_used.dart';
import '../../../../../../../post/widgets/post_details_grid.dart';
import '../../../../../../../post/widgets/post_header.dart';
import '../../../../../../../post/widgets/post_icons.dart';
import '../../../../../../../post/widgets/post_im_diloge.dart';
import '../../../../../../../sub_categories/sub_category_screen.dart';

class ExpandedPostView extends StatefulWidget {
  const ExpandedPostView({
    required this.postModel,
    required this.index,
    required this.listLenth,
    required this.postsToShow,
    required this.postHight,
    super.key,
    this.isProfile = false,
    this.isTurbo = false,
    this.issold = false,
    this.isFullPage = false,
    this.onViewed,
    this.isvisitor = false,
    this.ispreview = false,
    this.onUnsave,
    this.onIndexChanged,
    this.onBack,
    this.onSwipeToNext,
    this.onSwipeToPrevious,
  });

  final List<Post>? postsToShow;
  final bool isProfile;
  final bool isTurbo;
  final bool issold;
  final Post postModel;
  final int? index;
  final int? listLenth;
  final Function(int)? onIndexChanged;
  final bool isFullPage;
  final Function(String postId)? onViewed;
  final bool? isvisitor;
  final bool? ispreview;
  final VoidCallback? onUnsave;
  final double postHight;
  final VoidCallback? onBack;

  // ✅ FIX: called when the user keeps dragging vertically past the
  // bottom/top edge of this item's inner scroll view. Used by the parent
  // (TodayMotorsScreen) to advance/retreat the outer PageView, so swiping
  // from the very top or bottom of a Turbo item navigates to the
  // next/previous item — matching Stories/Reels behavior.
  final VoidCallback? onSwipeToNext;
  final VoidCallback? onSwipeToPrevious;

  @override
  State<ExpandedPostView> createState() => _ExpandedPostViewState();
}

class _ExpandedPostViewState extends State<ExpandedPostView>
    with SingleTickerProviderStateMixin {
  late bool isDamage;
  late bool isAuctionUsed;
  late bool isrent;

  bool hasBeenViewed = false;
  late AnimationController _progressController;
  bool _isProgressRunning = false;
  static const Duration _viewDuration = Duration(seconds: 5);
  final GlobalKey _repaintKey = GlobalKey();

  // ✅ FIX (v2): dedicated controller so we can read the inner scroll
  // view's position to know whether it's sitting at its top/bottom edge.
  late final ScrollController _scrollController;

  // ✅ FIX (v2): raw-pointer drag tracking, completely independent of
  // ScrollNotification/OverscrollNotification (which never fires under
  // BouncingScrollPhysics — that was the bug in the previous version) and
  // completely independent of _progressController/the gold bar. This is
  // just plain pointer math: how far has the finger moved since it went
  // down, and is the inner content already pinned at the edge in that
  // direction.
  double? _dragStartY;
  double _dragAccumulatedDy = 0;
  bool _dragHandled = false;
  static const double _swipeThreshold = 70.0;

  @override
  void initState() {
    super.initState();
    final post = widget.postModel.post!;
    final isAuction = post.businessGate?.toLowerCase() == 'auction';
    isAuctionUsed = isAuction;
    isDamage =
        !isAuction &&
        ((post.isDamage ?? false) ||
            (post.conditionMotor?.toLowerCase() == 'damage'));
    isrent = post.isRent ?? false;

    _progressController = AnimationController(
      vsync: this,
      duration: _viewDuration,
    );

    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(ExpandedPostView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postModel.post?.id != widget.postModel.post?.id) {
      _progressController.reset();
      _isProgressRunning = false;
      hasBeenViewed = false;
      // ✅ FIX (v2): reset drag tracking whenever this view is reused for a
      // different post (e.g. widget recycling), so a stale in-progress
      // drag from a previous item can't misfire here.
      _resetDragTracking();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startProgress() {
    if (!_isProgressRunning) {
      _isProgressRunning = true;
      _progressController.forward();
    }
  }

  void _stopProgress() {
    if (_isProgressRunning && _progressController.isAnimating) {
      _isProgressRunning = false;
      _progressController.stop();
    }
  }

  // ✅ FIX (v2): true once the inner scroll view can't scroll further up
  // (already showing its top), including the common case where the
  // content is shorter than the screen and isn't scrollable at all.
  bool _isAtTopEdge() {
    if (!_scrollController.hasClients) return true;
    final position = _scrollController.position;
    return position.pixels <= position.minScrollExtent + 0.5;
  }

  // ✅ FIX (v2): true once the inner scroll view can't scroll further down
  // (already showing its bottom), including the non-scrollable-content case.
  bool _isAtBottomEdge() {
    if (!_scrollController.hasClients) return true;
    final position = _scrollController.position;
    return position.pixels >= position.maxScrollExtent - 0.5;
  }

  void _resetDragTracking() {
    _dragStartY = null;
    _dragAccumulatedDy = 0;
    _dragHandled = false;
  }

  // ✅ FIX (v2): Listener gives us raw PointerEvents regardless of which
  // Scrollable "wins" the gesture arena, so this works even though the
  // inner SingleChildScrollView's own drag recognizer is the one actually
  // handling the touch. We just track net vertical movement of the finger
  // since it touched down, and once it crosses the threshold *while the
  // inner content is already pinned at the relevant edge*, we explicitly
  // drive the outer PageView. This has no dependency whatsoever on
  // ScrollNotification/OverscrollNotification (unreliable under
  // BouncingScrollPhysics) or on _progressController/the gold bar — it
  // works the instant the item is opened.
  void _handlePointerDown(PointerDownEvent event) {
    _dragStartY = event.position.dy;
    _dragAccumulatedDy = 0;
    _dragHandled = false;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_dragStartY == null || _dragHandled) return;

    _dragAccumulatedDy += event.delta.dy;

    if (_dragAccumulatedDy <= -_swipeThreshold) {
      // Net movement is upward past the threshold.
      if (_isAtBottomEdge()) {
        _dragHandled = true;
        widget.onSwipeToNext?.call();
      }
    } else if (_dragAccumulatedDy >= _swipeThreshold) {
      // Net movement is downward past the threshold.
      if (_isAtTopEdge()) {
        _dragHandled = true;
        widget.onSwipeToPrevious?.call();
      }
    }
  }

  void _handlePointerUp(PointerUpEvent event) => _resetDragTracking();

  void _handlePointerCancel(PointerCancelEvent event) => _resetDragTracking();

  // ✅ CHANGED: opens image as dialog above the page instead of a new route
  void _openFullImage(
    BuildContext context,
    List<String> images,
    int initialIndex,
  ) {
    int currentIdx = initialIndex;
    final PageController pageController = PageController(
      initialPage: initialIndex,
    );

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return GestureDetector(
              onTap: () => Navigator.of(dialogContext).pop(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                width: double.infinity,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: pageController,
                      itemCount: images.length,
                      onPageChanged: (i) =>
                          setDialogState(() => currentIdx = i),
                      itemBuilder: (_, index) {
                        return Center(
                          child: InteractiveViewer(
                            panEnabled: true,
                            minScale: 0.5,
                            maxScale: 4.0,
                            child: CachedNetworkImage(
                              imageUrl:
                                  '${ApiConstants.imageApi}${images[index]}',
                              width: double.infinity,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => const Center(
                                child: CupertinoActivityIndicator(),
                              ),
                              errorWidget: (_, __, ___) => const Icon(
                                Icons.error_outline,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    // close button
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 10,
                      right: 16,
                      child: GestureDetector(
                        onTap: () => Navigator.of(dialogContext).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.postModel.post!;
    final images = post.images ?? [];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final heroHeight = screenWidth * 0.65;
    final thumbHeight = images.length > 1 ? 110.h : 0.0;

    // elapsed time
    String elapsedTime = '';
    if (post.createdAt != null) {
      final postTime = DateTime.parse(
        post.createdAt!,
      ).add(const Duration(hours: 3));
      final diff = DateTime.now().difference(postTime);
      if (diff.inDays >= 1) {
        elapsedTime = diff.inDays == 1
            ? S.of(context).elapsedOneDay
            : S.of(context).elapsedDays(diff.inDays);
      } else if (diff.inHours >= 1) {
        elapsedTime = diff.inHours == 1
            ? S.of(context).elapsedOneHour
            : S.of(context).elapsedHours(diff.inHours);
      } else if (diff.inMinutes >= 1) {
        elapsedTime = diff.inMinutes == 1
            ? S.of(context).elapsedOneMinute
            : S.of(context).elapsedMinutes(diff.inMinutes);
      } else {
        elapsedTime = S.of(context).elapsedJustNow;
      }
    }

    return SizedBox(
      height: widget.postHight,
      child: VisibilityDetector(
        key: Key('expanded-post-${widget.postModel.post?.id}'),
        onVisibilityChanged: (info) {
          if (!mounted) return;
          if (info.visibleFraction > 0.6) {
            if (!hasBeenViewed) {
              hasBeenViewed = true;
              widget.onIndexChanged?.call(widget.index!);
              widget.onViewed?.call(post.id!.toString());
            }
            _startProgress();
          } else {
            _stopProgress();
          }
        },
        child: RepaintBoundary(
          key: _repaintKey,
          // ✅ FIX (v2): raw pointer tracking bridges swipes at the
          // top/bottom edge of the inner scroll view to the outer PageView
          // via widget.onSwipeToNext/onSwipeToPrevious — works immediately,
          // independent of the progress bar animation.
          child: Listener(
            onPointerDown: _handlePointerDown,
            onPointerMove: _handlePointerMove,
            onPointerUp: _handlePointerUp,
            onPointerCancel: _handlePointerCancel,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ══════════════════════════════════════════════
                  // 1. BACK BUTTON + POST HEADER (same row, so the
                  // arrow lines up with the avatar/name instead of
                  // sitting alone above it)
                  // ══════════════════════════════════════════════
                  Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (widget.onBack != null) {
                                widget.onBack!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 8.h,
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                color: ColorsManager.primaryText(context),
                                size: 18.sp,
                              ),
                            ),
                          ),
                          Expanded(
                            child: PostHeader(
                              post: widget.postModel,
                              isProfile: false,
                              isTurbo: false,
                              repaintKey: _repaintKey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ══════════════════════════════════════════════
                  // 2. CAR DETAILS
                  // ══════════════════════════════════════════════
                  Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    child: CarDetails(postModel: widget.postModel),
                  ),

                  Divider(
                    height: 1,
                    thickness: 0.5,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),

                  // ══════════════════════════════════════════════
                  // 3. HERO IMAGE
                  // ══════════════════════════════════════════════
                  if (images.isNotEmpty)
                    GestureDetector(
                      onTap: () => _openFullImage(context, images, 0),
                      child: Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: '${ApiConstants.imageApi}${images[0]}',
                            height: heroHeight,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              height: heroHeight,
                              color: ColorsManager.softGold(
                                context,
                              ).withValues(alpha: 0.15),
                              child: const Center(
                                child: CupertinoActivityIndicator(),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              height: heroHeight,
                              color: Colors.grey.shade300,
                              child: const Icon(
                                Icons.broken_image,
                                size: 48,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // image count badge
                          if (images.length > 1)
                            Positioned(
                              top: 10.h,
                              right: 10.w,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.photo_library_outlined,
                                      color: Colors.white,
                                      size: 12.sp,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      '${images.length}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // featured badge
                          if (post.feature == true)
                            Positioned(
                              top: 10.h,
                              left: 10.w,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorsManager.deepGold(
                                    context,
                                  ).withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  'Featured',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          // ✅ view count + elapsed time overlay (like MotorZone)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 15.w,
                                vertical: 3.h,
                              ),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                        '${post.countView ?? 0}',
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
                    ),

                  // ══════════════════════════════════════════════
                  // 4. REMAINING IMAGES
                  // ══════════════════════════════════════════════
                  if (images.length > 1)
                    Container(
                      height: thumbHeight,
                      color: isDark
                          ? Colors.grey.shade900
                          : Colors.grey.shade100,
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 8.h,
                      ),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: images.length - 1,
                        itemBuilder: (context, index) {
                          final imgIndex = index + 1;
                          return GestureDetector(
                            onTap: () =>
                                _openFullImage(context, images, imgIndex),
                            child: Container(
                              width: 90.w,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: ColorsManager.deepGold(
                                    context,
                                  ).withValues(alpha: 0.4),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.3 : 0.08,
                                    ),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7.r),
                                child: CachedNetworkImage(
                                  imageUrl:
                                      '${ApiConstants.imageApi}${images[imgIndex]}',
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(
                                    color: ColorsManager.softGold(
                                      context,
                                    ).withValues(alpha: 0.15),
                                  ),
                                  errorWidget: (_, __, ___) => const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  // ══════════════════════════════════════════════
                  // 5. POST DETAILS GRID
                  // ══════════════════════════════════════════════
                  BlocProvider(
                    create: (_) => PostThumbnailCubit(dio),
                    child: PostDetailsGrid(postModel: widget.postModel),
                  ),

                  Divider(
                    height: 1,
                    thickness: 0.5,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),

                  // ══════════════════════════════════════════════
                  // 6. PRICE
                  // ══════════════════════════════════════════════
                  if (!isrent) ...[
                    isAuctionUsed
                        ? UsedAuction(postModel: widget.postModel)
                        : isDamage
                        ? SellDamage(postModel: widget.postModel)
                        : SellUsedDetailes(postModel: widget.postModel),
                  ],
                  if (isrent) RentPricenNew(postModel: widget.postModel),

                  Divider(
                    height: 1,
                    thickness: 0.5,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),

                  // ══════════════════════════════════════════════
                  // 7. POST ICONS
                  // ══════════════════════════════════════════════
                  if (!widget.ispreview!)
                    PostIcons(
                      postModel: widget.postModel,
                      onUnsave: widget.onUnsave,
                      postId: widget.postModel.post!.id ?? 0,
                    ),

                  // ══════════════════════════════════════════════
                  // 8. PROGRESS BAR
                  // ══════════════════════════════════════════════
                  if (!widget.ispreview!)
                    AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        return Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 6.h,
                          ),
                          height: 3.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.r),
                            color: Colors.grey.withValues(alpha: 0.25),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressController.value,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2.r),
                                color: ColorsManager.deepGold(context),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        ),
      ),
    ); // closes RepaintBoundary -> VisibilityDetector -> SizedBox
  }
}
