import 'package:damarota_new/features/post/widgets/phone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';

import 'package:damarota_new/core/GeneralService/follow_service.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/reusableborderedimage.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:damarota_new/features/myfollowing/model/FollowedUser.dart';
import 'package:damarota_new/features/post/model/plate_model.dart';
import 'package:damarota_new/features/post/widgets/post_icons.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/cubit/plate_like_cubit.dart';
import 'package:damarota_new/features/share/share_dialog.dart';
import 'package:damarota_new/generated/assets.dart';

/// Icons row for a plate post (like, save, share, call, beep, WhatsApp) using PlatePostsController API.
class PlatePostIcons extends StatelessWidget {
  const PlatePostIcons({super.key, required this.platePost});

  final PlatePost platePost;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isPortrait = mediaQuery.orientation == Orientation.portrait;
    final plate = platePost.post!;
    final postId = plate.id!;

    return BlocBuilder<PlateLikeCubit, Map<int, PlateLikeState>>(
      builder: (context, state) {
        final postState = state[postId] ??
            PlateLikeState(
              isLiked: platePost.isLikes ?? false,
              isSaved: platePost.isSave ?? false,
              likeCount: plate.likeCount ?? 0,
              saveCount: plate.saveCount ?? 0,
              shareCount: plate.countShare ?? 0,
              callCount: plate.countCall ?? 0,
              whatsAppCount: plate.countWhatsApp ?? 0,
              beepCount: plate.countBeep ?? 0,
            );

        return Container(
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            border: Border(
              top: BorderSide(
                color: ColorsManager.gray(context).withOpacity(0.3),
                width: 1.0,
              ),
              bottom: BorderSide(
                color: ColorsManager.gray(context).withOpacity(0.3),
                width: 1.0,
              ),
            ),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(8.r),
              topLeft: Radius.circular(8.r),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: 5.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Call
                _buildCall(context, isPortrait, postState, postId),
                // Like
                _buildLike(context, isPortrait, postState, postId),
                // Share
                _buildShare(context, isPortrait, postState, postId),
                // Save
                _buildSave(context, isPortrait, postState, postId),
                // Beep
                _buildBeep(context, isPortrait, postState, postId),
                // WhatsApp
                _buildWhatsApp(context, isPortrait, postState, postId),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCall(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return SizedBox(
      height: 25.h,
      child: Row(
        children: [
          SizedBox(
            height: 24.h,
            width: 30.w,
            child: AnimatedButton(
              postId: postId,
              iscall: true,
              onTap: () async {
                SoundHelper.playClickSound();
                if (uId == null) {
                  showNeedLoginSheet(context);
                  return;
                }

                context
                    .read<PlateLikeCubit>()
                    .addCall(platePost.post!.id!, uId!);
              },
              width: isPortrait ? 24.w : 49.w,
              height: isPortrait ? 24.h : 49.h,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons01,
              assetPathClicked: Assets.socialIcons01,
            ),
          ),
          Text('${postState.callCount} ',
              style: TextStyles.numbersText(context)),
        ],
      ),
    );
  }

  Widget _buildLike(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return Row(
      children: [
        SizedBox(
          height: 21.h,
          width: 30.w,
          child: AnimatedButton(
            postId: postId,
            onTap: () {
              SoundHelper.playClickSound();
              if (uId == null) {
                showNeedLoginSheet(context);
                return;
              }
              context.read<PlateLikeCubit>().toggleLike(
                    postId,
                    uId!,
                    postState.isLiked,
                    postState,
                  );
            },
            width: isPortrait ? 21.w : 49.w,
            height: isPortrait ? 21.h : 49.h,
            isPortrait: isPortrait,
            assetPath: Assets.socialIcons02,
            assetPathClicked: Assets.usedSocialIcons2,
            isClicked: postState.isLiked,
          ),
        ),
        Text('${postState.likeCount} ', style: TextStyles.numbersText(context)),
      ],
    );
  }

  Widget _buildShare(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return Row(
      children: [
        SizedBox(
          height: 21.h,
          width: 30.w,
          child: AnimatedButton(
            postId: postId,
            onTap: () {
              SoundHelper.playClickSound();
              if (uId == null) {
                showNeedLoginSheet(context);
                return;
              }
              _showShareBottomSheet(context).then((_) {
                context.read<PlateLikeCubit>().addShare(postId, uId!);
              });
            },
            width: isPortrait ? 21.w : 49.w,
            height: isPortrait ? 21.h : 49.h,
            isPortrait: isPortrait,
            assetPath: Assets.socialIcons03,
            assetPathClicked: Assets.socialIcons03,
            isClicked: false,
          ),
        ),
        Text('${postState.shareCount} ',
            style: TextStyles.numbersText(context)),
      ],
    );
  }

  Widget _buildSave(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return Row(
      children: [
        SizedBox(
          height: 21.h,
          width: 30.w,
          child: AnimatedButton(
            postId: postId,
            onTap: () {
              SoundHelper.playClickSound();
              if (uId == null) {
                showNeedLoginSheet(context);
                return;
              }
              context
                  .read<PlateLikeCubit>()
                  .toggleSave(postId, uId!, postState);
            },
            width: isPortrait ? 21.w : 49.w,
            height: isPortrait ? 21.h : 49.h,
            isPortrait: isPortrait,
            assetPath: Assets.socialIcons04,
            assetPathClicked: Assets.usedSocialIcons4,
            isClicked: postState.isSaved,
          ),
        ),
        Text('${postState.saveCount} ', style: TextStyles.numbersText(context)),
      ],
    );
  }

  Widget _buildBeep(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return Row(
      children: [
        SizedBox(
          height: 21.h,
          width: 30.w,
          child: AnimatedButton(
            postId: postId,
            onTap: () {
              SoundHelper.playClickSound();
              if (uId == null) {
                showNeedLoginSheet(context);
                return;
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => PlateBeepBottomSheet(
                  userId: uId!,
                  platPostId: postId,
                  plateLikeCubit: context.read<PlateLikeCubit>(),
                ),
              );
            },
            width: isPortrait ? 21.w : 49.w,
            height: isPortrait ? 21.h : 49.h,
            isPortrait: isPortrait,
            assetPath: Assets.socialIcons05,
            assetPathClicked: Assets.socialIcons05,
            isClicked: false,
          ),
        ),
        Text('${postState.beepCount} ', style: TextStyles.numbersText(context)),
      ],
    );
  }

  Widget _buildWhatsApp(BuildContext context, bool isPortrait,
      PlateLikeState postState, int postId) {
    return SizedBox(
      height: 27.h,
      child: Row(
        children: [
          SizedBox(
            width: 35.w,
            height: 27.h,
            child: AnimatedButton(
              postId: postId,
              iscall: true,
              onTap: () async {
                SoundHelper.playClickSound();
                if (uId != null) {
                  context.read<PlateLikeCubit>().addWhatsApp(postId, uId!);
                }
              },
              width: isPortrait ? 27.w : 56.w,
              height: isPortrait ? 27.h : 56.h,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons06,
              assetPathClicked: Assets.socialIcons06,
              isClicked: false,
            ),
          ),
          Text('${postState.whatsAppCount}',
              style: TextStyles.numbersText(context)),
        ],
      ),
    );
  }

  Future<void> _showShareBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ShareDialog(
          content: "Check out this plate ad on Damarota!",
        );
      },
    );
  }
}

/// Bottom sheet to tag a friend (beep/mention) on a plate post.
class PlateBeepBottomSheet extends StatefulWidget {
  final String userId;
  final int platPostId;
  final PlateLikeCubit plateLikeCubit;

  const PlateBeepBottomSheet({
    super.key,
    required this.userId,
    required this.platPostId,
    required this.plateLikeCubit,
  });

  @override
  State<PlateBeepBottomSheet> createState() => _PlateBeepBottomSheetState();
}

class _PlateBeepBottomSheetState extends State<PlateBeepBottomSheet> {
  String? selectedUserId;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<FollowedUser> filteredFollowing = [];
  List<FollowedUser> allFollowing = [];

  @override
  void initState() {
    super.initState();
    _loadFollowing();
    _searchController.addListener(_filterFollowing);
  }

  Future<void> _loadFollowing() async {
    try {
      final service = FollowService(Dio());
      final list = await service.getMyFollowingWithBeepStatusForPost(
        widget.userId,
        widget.platPostId,
      );
      if (mounted) {
        setState(() {
          allFollowing = list;
          filteredFollowing = list;
        });
      }
    } catch (e) {
      if (mounted)
        setState(() {
          allFollowing = [];
          filteredFollowing = [];
        });
    }
  }

  void _filterFollowing() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredFollowing = allFollowing.where((user) {
        final name = '${user.firstName} ${user.lastName}'.toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: mediaQuery.viewInsets.bottom + 16,
        top: 16,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Tag your friend for the plate post!",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Search for your friend\'s name...',
                  prefixIcon: Icon(Icons.search,
                      color: ColorsManager.deepGold(context)),
                  filled: true,
                  fillColor: ColorsManager.moreLightGray(context),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide(
                        color: ColorsManager.deepGold(context), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide(
                        color: ColorsManager.deepGold(context), width: 2),
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: mediaQuery.size.height * 0.35,
                child: filteredFollowing.isEmpty
                    ? const Center(child: Text('No matching friends found.'))
                    : ListView.separated(
                        itemCount: filteredFollowing.length,
                        separatorBuilder: (_, __) => const Divider(height: 0),
                        itemBuilder: (context, index) {
                          final user = filteredFollowing[index];
                          final isSelected = user.id == selectedUserId;
                          final isBeeped = user.isBeeped == true;
                          return ListTile(
                            leading: ReusableBorderedImage(
                              imageUrl:
                                  "${ApiConstants.imageApi}${user.imageLogo ?? ''}",
                              size: 40,
                            ),
                            title: Text(
                              user.lastName != null &&
                                      user.lastName!.trim().isNotEmpty
                                  ? '${user.firstName} ${user.lastName}'
                                  : user.firstName,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: isBeeped ? Colors.grey.shade800 : null,
                              ),
                            ),
                            subtitle: isBeeped
                                ? const Text('already been tagged',
                                    style: TextStyle(
                                        color: Colors.redAccent, fontSize: 12))
                                : null,
                            trailing: isSelected
                                ? Icon(Icons.check,
                                    color: ColorsManager.deepGold(context))
                                : null,
                            tileColor:
                                isBeeped ? Colors.grey : Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7)),
                            onTap: () {
                              if (isBeeped) {
                                Constants.showToast(
                                    msg:
                                        "This user has already been tagged in this post");
                                return;
                              }
                              setState(() {
                                selectedUserId = user.id;
                                _descriptionController.clear();
                              });
                            },
                          );
                        },
                      ),
              ),
              const SizedBox(height: 16),
              if (selectedUserId != null) ...[
                TextField(
                  controller: _descriptionController,
                  maxLength: 20,
                  decoration: InputDecoration(
                    labelText: 'Optional message',
                    filled: true,
                    fillColor: ColorsManager.moreLightGray(context),
                    counterText: '',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide(
                          color: ColorsManager.deepGold(context), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide(
                          color: ColorsManager.deepGold(context), width: 2),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: selectedUserId == null ? Colors.grey : null,
                  gradient: selectedUserId != null
                      ? GradientsManager.mainGoldGradient(context)
                      : null,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: ElevatedButton.icon(
                  onPressed: selectedUserId == null
                      ? null
                      : () async {
                          final description =
                              _descriptionController.text.trim();
                          final finalDescription = description.isNotEmpty
                              ? description
                              : 'Sent you a beep!';
                          await widget.plateLikeCubit.addBeep(
                            platPostId: widget.platPostId,
                            userId: widget.userId,
                            userMentionId: selectedUserId!,
                            description: finalDescription,
                          );
                          if (context.mounted) Navigator.pop(context);
                        },
                  icon: const Icon(Icons.send),
                  label: const Text('Beep Now', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 24),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
