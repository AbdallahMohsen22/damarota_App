// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/car_detailes.dart';
import 'package:damarota_new/features/post/widgets/full_page_image_view.dart';
import 'package:damarota_new/features/post/widgets/money_details/acction_used.dart';
import 'package:damarota_new/features/post/widgets/money_details/rental_price.dart';
import 'package:damarota_new/features/post/widgets/money_details/sell_damage.dart';
import 'package:damarota_new/features/post/widgets/post_header.dart';
import 'package:damarota_new/features/post/widgets/post_images.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/helpers/spacing.dart';
import '../../generated/l10n.dart';
import '../sub_categories/sub_category_screen.dart';
import 'cubit/post_thumbnail_cubit.dart';
import 'widgets/money_details/sell_new_used.dart';
import 'widgets/post_icons.dart';

class PostView extends StatefulWidget {
  PostView({
    required this.postModel,
    required this.index,
    required this.listLenth,
    super.key,
    this.isProfile = false,
    this.isTurbo = false,
    required this.postsToShow,
    this.onIndexChanged,
    this.issold = false,
    this.isFullPage = false,
    this.onViewed,
    this.isvisitor = false,
    this.ispreview = false,
    this.onUnsave,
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

  @override
  State<PostView> createState() => _PostViewState();
}

class _PostViewState extends State<PostView> {
  late bool isDamage;
  late bool isAuctionUsed;
  late bool isrent;

  bool hasBeenViewed = false;
  bool showGridView = false;
  final GlobalKey _repaintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final post = widget.postModel.post!;
    if (post == null) return;
    setState(() {
      final isAuction = post.businessGate?.toLowerCase() == 'auction';
      isAuctionUsed = isAuction;
      isDamage =
          !isAuction &&
          ((post.isDamage ?? false) ||
              (post.conditionMotor?.toLowerCase() == 'damage'));
      isrent = post.isRent ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.postModel.post!;
    // ✅ FIX: use theme-aware scaffold background instead of hardcoded Colors.white
    final cardColor = Theme.of(context).scaffoldBackgroundColor;

    // ✅ NEW: sold flag — drives the "SOLD" stamp over the images area
    final bool isPostSold = post.sold ?? false;
    if (post == null) return const SizedBox.shrink();

    return VisibilityDetector(
      key: Key('post-${widget.index}'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.6 && !hasBeenViewed) {
          hasBeenViewed = true;
          widget.onIndexChanged?.call(widget.index!);
          widget.onViewed?.call(post.id!.toString());

          // ✅ Fetch thumbnails for this post
          final postId = post.id;
          if (postId != null) {
            context.read<PostThumbnailCubit>().fetchThumbnails(postId);
          }
        }
      },
      child: RepaintBoundary(
        key: _repaintKey,
        child: Container(
          color: ColorsManager.lightGray(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.0),
            child: Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: BoxDecoration(
                // ✅ FIX: was Colors.white — now theme-aware
                color: cardColor,
                borderRadius: BorderRadius.circular(
                  10.r,
                ), // ✅ كانت topLeft/topRight بس — دلوقتي الأربع زوايا زي كونتينر الأيقونات بالظبط
                border: Border(
                  top: BorderSide(color: ColorsManager.gray(context)),
                ),

                // borderRadius: BorderRadius.only(
                //   topLeft: Radius.circular(10.r),
                //   topRight: Radius.circular(10.r),
                // ),
                // border: Border(
                //   top: BorderSide(color: ColorsManager.gray(context)),
                //   left: BorderSide.none,
                //   right: BorderSide.none,
                // ),
              ),
              child: Column(
                children: [
                  if (!widget.isProfile &&
                      !widget.isTurbo &&
                      !widget.isvisitor!)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: Container(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.h,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(10.r),
                              bottomRight: Radius.circular(10.r),
                            ),
                            border: Border(
                              bottom: BorderSide(
                                color: ColorsManager.gray(context),
                              ),
                              left: BorderSide.none,
                              right: BorderSide.none,
                            ),
                          ),
                          child: PostHeader(
                            post: widget.postModel,
                            isProfile: widget.isProfile,
                            isTurbo: widget.isTurbo,
                            repaintKey: _repaintKey,
                          ),
                        ),
                      ),
                    ),
                  verticalSpace(3.h),
                  if (widget.isProfile || widget.isTurbo || widget.isvisitor!)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CarDetails(postModel: widget.postModel),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: PostHeader(
                            post: widget.postModel,
                            isProfile: widget.isProfile,
                            isTurbo: widget.isTurbo,
                            issold: widget.issold,
                            showOnlyDots: true,
                            isvisitor: widget.isvisitor,
                            repaintKey: _repaintKey,
                          ),
                        ),
                      ],
                    )
                  else
                    CarDetails(postModel: widget.postModel),

                  // ✅ NEW: wrap just the images area in a Stack so the
                  // "SOLD" stamp sits on top of the photos/carousel only,
                  // without touching layout of anything above/below it.
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      widget.isFullPage
                          ? FullPagePostView(postModel: widget.postModel)
                          : BlocProvider(
                              create: (_) => PostThumbnailCubit(Dio()),
                              child: PostImages(
                                postModel: widget.postModel,
                                showGridView: showGridView,
                                // ✅ FIX: كانت مش بتتبعت خالص، فكانت
                                // PostImages بتفضل تحمّل الصور كـ
                                // CachedNetworkImage على مسار ملف محلي
                                // (بيانات المعاينة) بدل Image.file، فما
                                // كانتش بتظهر أثناء المعاينة.
                                isPreview: widget.ispreview ?? false,
                                onShowGridViewChanged: (value) {
                                  setState(() {
                                    showGridView = value;
                                  });
                                },
                              ),
                            ),
                      // if (isPostSold) const _SoldStamp(),
                      if (isPostSold)
                        const Positioned.fill(child: _SoldWheelBadge()),
                    ],
                  ),

                  if (!isrent) ...[
                    isAuctionUsed
                        ? UsedAuction(postModel: widget.postModel)
                        : isDamage
                        ? SellDamage(postModel: widget.postModel)
                        : SellUsedDetailes(postModel: widget.postModel),
                  ],
                  if (isrent) RentPricenNew(postModel: widget.postModel),
                  verticalSpace(3),
                  if (!widget.ispreview!)
                    PostIcons(
                      postModel: widget.postModel,
                      onUnsave: widget.onUnsave,
                      postId: widget.postModel.post!.id ?? 0,
                      repaintKey: _repaintKey,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ✅ NEW: A clear, distinctive "SOLD" stamp overlaid on the post images.
/// - IgnorePointer: never blocks taps on the carousel/gallery underneath.
/// - Dark scrim behind the ribbon: keeps the stamp legible over any photo,
///   in both light and dark mode.
/// - Rotated ribbon + double border: reads as a classic "stamped" sold
///   sticker at a glance, distinct from any other badge/label in the UI.
class _SoldStamp extends StatelessWidget {
  const _SoldStamp();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle dark scrim so the stamp stays legible over bright photos
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.15)),
          ),
          Transform.rotate(
            angle: -0.35, // ~ -20°, classic stamp tilt
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFC62828), // strong red
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                S.of(context).sold,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  shadows: const [Shadow(color: Colors.black38, blurRadius: 3)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ NEW: Rotating "SOLD" wheel badge overlaid on the post images.
/// - Gray scrim behind the wheel: makes the wheel pop over any photo,
///   matching the client's request ("شادو رمادي كامل").
/// - RotationTransition: same spin behavior as [RotatingWheel] /
///   [AskDamarotaButton]'s wheel, so it's visually consistent with the
///   rest of the app.
/// - IgnorePointer: never blocks taps on the carousel/gallery underneath.
class _SoldWheelBadge extends StatefulWidget {
  const _SoldWheelBadge();

  @override
  State<_SoldWheelBadge> createState() => _SoldWheelBadgeState();
}

class _SoldWheelBadgeState extends State<_SoldWheelBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Full gray shadow over the post image, as requested by the client
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),
          RotationTransition(
            turns: _controller,
            child: Image.asset(
              'assets/images/wheelsold.png',
              width: 150.w,
              height: 150.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
