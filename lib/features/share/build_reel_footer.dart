import 'package:damarota_new/core/deep_link_handler.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/Get_all_reels/cuibt/all_reels_cuibt.dart';
import 'package:damarota_new/features/post/widgets/phone.dart';
import 'package:damarota_new/features/share/share_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/ReelStoryBeepBottomSheet.dart';
import '../../generated/assets.dart';
import '../../generated/l10n.dart';
import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../like_on_reels_story/cuibt/reel_interaction/reel_reaction_type.dart';
import '../reels/cuibt/reels_cuibt.dart';
import '../reels/model/reels_model.dart';
import 'interaction_icons.dart';

class ReelFooterWidget extends StatelessWidget {
  final Reel reel;
  final String uId;
  final bool iscard;
  final bool isprofile;

  const ReelFooterWidget({
    Key? key,
    required this.reel,
    required this.uId,
    this.iscard = false,
    required this.isprofile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveUserId = uId.isNotEmpty ? uId : guestUserId;

    return BlocBuilder<LikeReelStoryCubit, Map<int, LikeReelStoryState>>(
      builder: (context, likeState) {
        final storyState =
            likeState[reel.reel.storyId] ??
            LikeReelStoryState(
              isLiked: false,
              likeCount: 0,
              callCount: 0,
              shareCount: 0,
              whatsAppCount: 0,
              beepCount: 0,
            );

        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.75), Colors.transparent],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // --- Call Button ---
                _FooterButton(
                  onTap: () async {
                    context.read<LikeReelStoryCubit>().addCall(
                      postId: reel.reel.storyId,
                      userId: effectiveUserId ?? "",
                      fallbackState: storyState,
                    );
                    callNumber(reel.user.phoneNumber);
                  },
                  icon: Image.asset(
                    Assets.socialIcons01,
                    width: 28.w,
                    height: 28.h,
                    fit: BoxFit.contain,
                    color: Colors.white,
                  ),
                  count: "${storyState.callCount}",
                ),

                // --- Like Button ---
                _FooterButton(
                  onTap: () => context.read<LikeReelStoryCubit>().toggleLike(
                    reel.reel.storyId,
                    uId,
                  ),
                  icon: storyState.isLiked
                      ? Image.asset(
                          Assets.usedSocialIcons2,
                          width: 28.w,
                          height: 28.h,
                          fit: BoxFit.scaleDown,
                          color: const Color(0xFFD2B095),
                        )
                      : Image.asset(
                          Assets.socialIcons02,
                          width: 28.w,
                          height: 28.h,
                          fit: BoxFit.scaleDown,
                          color: Colors.white,
                        ),
                  count: "${storyState.likeCount}",
                ),

                // --- Share Button ---
                _FooterButton(
                  onTap: () async {
                    await Share.share(
                      '${S.of(context).checkOutThisTrend}\n${DeepLinkHandler.storyShareLink(reel.reel.storyId)}',
                    );
                    context.read<LikeReelStoryCubit>().addShare(
                      userId: uId,
                      postId: reel.reel.storyId,
                    );
                  },
                  icon: Image.asset(
                    Assets.socialIcons03,
                    width: 28.w,
                    height: 28.h,
                    fit: BoxFit.contain,
                    color: Colors.white,
                  ),
                  count: "${storyState.shareCount}",
                ),

                // --- Beep Button ---
                _FooterButton(
                  onTap: () async {
                    final reelStoryCubit = context.read<LikeReelStoryCubit>();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ReelStoryBeepBottomSheet(
                        userId: uId,
                        storyId: reel.reel.storyId,
                        likeReelStoryCubit: reelStoryCubit,
                      ),
                    );
                  },
                  icon: Image.asset(
                    Assets.socialIcons05,
                    width: 28.w,
                    height: 28.h,
                    color: Colors.white,
                  ),
                  count: "${storyState.beepCount}",
                ),

                // --- WhatsApp Button ---
                _FooterButton(
                  onTap: () async {
                    context.read<LikeReelStoryCubit>().addWhatsApp(
                      postId: reel.reel.storyId,
                      userId: effectiveUserId ?? "",
                      fallbackState: storyState,
                    );
                    sendWhatsAppMessage(reel.user.whatsAppNumber, '');
                  },
                  icon: Image.asset(
                    Assets.socialIcons06,
                    width: 28.w,
                    height: 28.h,
                    fit: BoxFit.contain,
                    color: Colors.white,
                  ),
                  count: "${storyState.whatsAppCount}",
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FooterButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget icon;
  final String count;

  const _FooterButton({
    required this.onTap,
    required this.icon,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            SizedBox(width: 4.w),
            Text(
              count,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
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
    );
  }
}
