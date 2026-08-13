import 'package:damarota_new/core/deep_link_handler.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/post/widgets/phone.dart';
import 'package:damarota_new/features/share/share_dialog.dart';
import 'package:damarota_new/generated/assets.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/ReelStoryBeepBottomSheet.dart';
import '../../generated/l10n.dart';
import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../like_on_reels_story/story_interaction/story_interaction_cubit.dart';
import '../stories/model/stories_model.dart';
import 'interaction_icons.dart';

class StoryFooterWidget extends StatelessWidget {
  final Story story;
  final String uId;
  final bool? iscard;

  const StoryFooterWidget({
    Key? key,
    required this.story,
    required this.uId,
    this.iscard = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveUserId = uId.isNotEmpty ? uId : guestUserId;

    return BlocBuilder<LikeReelStoryCubit, Map<int, LikeReelStoryState>>(
      builder: (context, likeState) {
        final storyState =
            likeState[story.story.storyId] ??
            LikeReelStoryState(
              isLiked: story.story.isLike ?? false,
              likeCount: story.story.likeCount ?? 0,
              callCount: story.story.countCall ?? 0,
              shareCount: story.story.countShare ?? 0,
              whatsAppCount: story.story.countWhatsApp ?? 0,
              beepCount: story.story.countBeep ?? 0,
            );

        final likeCubit = LikeReelStoryCubit.get(context);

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
                // --- Call Icon ---
                _FooterButton(
                  onTap: () async {
                    likeCubit.addCall(
                      postId: story.story.storyId,
                      userId: effectiveUserId ?? "",
                      fallbackState: storyState,
                    );
                    callNumber(story.user.phoneNumber);
                  },
                  icon: Image.asset(
                    Assets.socialIcons01,
                    color: Colors.white,
                    width: 28.w,
                    height: 28.h,
                    fit: BoxFit.contain,
                  ),
                  count: "${storyState.callCount}",
                ),

                // --- Like Button ---
                _FooterButton(
                  onTap: () {
                    likeCubit.toggleLike(story.story.storyId, uId);
                  },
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
                // --- Share Icon ---
                _FooterButton(
                  onTap: () async {
                    await Share.share(
                      '${S.of(context).checkOutThisStory}\n${DeepLinkHandler.storyShareLink(story.story.storyId)}',
                    );
                    likeCubit.addShare(
                      userId: uId,
                      postId: story.story.storyId,
                    );
                  },
                  icon: Image.asset(
                    Assets.socialIcons03,
                    width: 28.w,
                    height: 28.h,
                    color: Colors.white,
                  ),
                  count: "${storyState.shareCount}",
                ),

                // --- Beep Icon ---
                _FooterButton(
                  onTap: () async {
                    final reelStoryCubit = context.read<LikeReelStoryCubit>();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ReelStoryBeepBottomSheet(
                        userId: uId,
                        storyId: story.story.storyId,
                        likeReelStoryCubit: reelStoryCubit,
                      ),
                    );

                    // await likeCubit.addBeep(
                    //   userId: uId,
                    //   postId: story.story.storyId,
                    //   userMentionId: story.user.userId ?? '',
                    //   description: 'تم إرسال بيب 🎯',
                    // );
                  },
                  icon: Image.asset(
                    Assets.socialIcons05,
                    width: 28.w,
                    height: 28.h,
                    color: Colors.white,
                  ),
                  count: "${storyState.beepCount}",
                ),

                // --- WhatsApp Icon ---
                _FooterButton(
                  onTap: () async {
                    likeCubit.addWhatsApp(
                      postId: story.story.storyId,
                      userId: effectiveUserId ?? "",
                      fallbackState: storyState,
                    );
                    sendWhatsAppMessage(story.user.whatsAppNumber, '');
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

// ── Helper widget: icon + count with shadow for readability ──────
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
