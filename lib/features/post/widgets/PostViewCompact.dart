// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/car_detailes.dart';
import 'package:damarota_new/features/post/widgets/money_details/acction_used.dart';
import 'package:damarota_new/features/post/widgets/money_details/sell_damage.dart';
import 'package:damarota_new/features/post/widgets/post_header.dart';
import 'package:damarota_new/features/post/widgets/post_icons.dart';
import 'package:damarota_new/features/post/widgets/post_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../sub_categories/sub_category_screen.dart';
import '../cubit/post_thumbnail_cubit.dart';
import 'money_details/rental_price.dart';
import 'money_details/sell_new_used.dart';
import 'post_details_grid.dart';

class PostViewCompact extends StatefulWidget {
  PostViewCompact({
    required this.postModel,
    required this.index,
    required this.listLenth,
    super.key,
    this.isProfile = false,
    this.isTurbo = false,
    required this.postsToShow,
    this.onIndexChanged,
  });

  final List<Post>? postsToShow;
  final bool isProfile;
  final bool isTurbo;
  Post postModel;
  int? index = 0;
  int? listLenth = 0;
  Function(int)? onIndexChanged;

  @override
  State<PostViewCompact> createState() => _PostViewCompactState();
}

class _PostViewCompactState extends State<PostViewCompact> {
  int currentIndex = 0;

  bool isDamage = false;
  bool isAuctionUsed = false;
  bool isrent = false;

  // controls whether "See Details" view is shown
  bool _showFullDetails = false;
  // controls whether PostImages shows its grid overlay
  bool _showImageGrid = false;
  final GlobalKey _repaintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final post = widget.postModel.post!;
    final isAuction = post.businessGate?.toLowerCase() == 'auction';
    isAuctionUsed = isAuction;
    isDamage = !isAuction &&
        ((post.isDamage ?? false) ||
            (post.conditionMotor?.toLowerCase() == 'damage'));
    isrent = post.isRent ?? false;
  }

  /// Auto-collapse when post scrolls out of view (< 30% visible)
  // void _onVisibilityChanged(VisibilityInfo info) {
  //   if (!mounted) return;
  //   if (info.visibleFraction < 0.3 && _showFullDetails) {
  //     setState(() {
  //       _showFullDetails = false;
  //       _showImageGrid = false;
  //     });
  //   }
  // }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted) return;
    // ← أضف: لما البوست يظهر، أخبر الـ parent بالـ index
    if (info.visibleFraction > 0.6) {
      widget.onIndexChanged?.call(widget.index!);
    }
    if (info.visibleFraction < 0.3 && _showFullDetails) {
      setState(() {
        _showFullDetails = false;
        _showImageGrid = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    currentIndex = (widget.listLenth! - 1) - widget.index!;
    final cardColor = Theme.of(context).scaffoldBackgroundColor;

    return VisibilityDetector(
      key: Key('compact-post-${widget.postModel.post?.id}-${widget.index}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: RepaintBoundary(
        key: _repaintKey,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(0.r),
            border: Border.all(color: ColorsManager.gray(context)),
            color: cardColor,
          ),
          child: Column(
            children: [
              // ── Header (only in full details mode) ──────────────
              if (!widget.isProfile && !widget.isTurbo)
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 250),
                  crossFadeState: _showFullDetails
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: PostHeader(
                    post: widget.postModel,
                    isProfile: widget.isProfile,
                    isTurbo: widget.isTurbo,
                    repaintKey: _repaintKey,
                  ),
                  secondChild: const SizedBox.shrink(),
                ),

              if (widget.isProfile || widget.isTurbo)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: CarDetails(postModel: widget.postModel)),
                    PostHeader(
                      post: widget.postModel,
                      isProfile: widget.isProfile,
                      isTurbo: widget.isTurbo,
                      showOnlyDots: true,
                      repaintKey: _repaintKey,
                    ),
                  ],
                )
              else
                CarDetails(postModel: widget.postModel),

              // ── Images + See Details overlay (full details mode) ──
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 250),
                crossFadeState: _showFullDetails
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: BlocProvider(
                  create: (_) => PostThumbnailCubit(dio),
                  child: PostImages(
                    postModel: widget.postModel,
                    showGridView: _showImageGrid,
                    onShowGridViewChanged: (val) {
                      setState(() => _showImageGrid = val);
                    },
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),

              // // ── Spec grid (full details mode, no image overlay) ──
              // if (_showFullDetails && !_showImageGrid)
              //   PostDetailsGrid(postModel: widget.postModel),

              // ── Price section ────────────────────────────────────
              if (!isrent) ...[
                isAuctionUsed
                    ? UsedAuction(postModel: widget.postModel)
                    : isDamage
                        ? SellDamage(postModel: widget.postModel)
                        : SellUsedDetailes(
                            postModel: widget.postModel,
                            showFullDetails: _showFullDetails,
                            isCompact: true,
                          ),
              ],
              if (isrent) RentPricenNew(postModel: widget.postModel),

              // ── Icons ────────────────────────────────────────────
              PostIcons(
                postModel: widget.postModel,
                postId: widget.postModel.post!.id ??
                    0, // ✅ Pass postId for guest tracking
              ),

              // // ── Show More / Show Less button ─────────────────────
              // GestureDetector(
              //   onTap: () {
              //     setState(() {
              //       _showFullDetails = !_showFullDetails;
              //       if (_showFullDetails) {
              //         // "Show More" = تلقائياً "See Details"
              //         _showImageGrid = true;
              //       } else {
              //         // "Show Less" = reset كل حاجة
              //         _showImageGrid = false;
              //       }
              //     });
              //   },
              //   child: Container(
              //     width: double.infinity,
              //     padding: EdgeInsets.symmetric(vertical: 6.h),
              //     alignment: Alignment.center,
              //     child: Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         Text(
              //           _showFullDetails ? 'Show Less' : 'Show More',
              //           style: TextStyle(
              //             color: Theme.of(context).primaryColor,
              //             fontWeight: FontWeight.bold,
              //             fontSize: 12.sp,
              //           ),
              //         ),
              //         SizedBox(width: 4.w),
              //         Icon(
              //           _showFullDetails
              //               ? Icons.keyboard_arrow_up
              //               : Icons.keyboard_arrow_down,
              //           color: Theme.of(context).primaryColor,
              //           size: 16.sp,
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
