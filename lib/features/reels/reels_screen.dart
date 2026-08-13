import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/reels/model/reels_model.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:typed_data';
import '../../core/helpers/post_image_saver.dart';
import '../../core/routing/routes.dart';
import '../../core/services/reel_cache_service.dart';
import '../../core/shared_constants.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';

import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../share/build_reel_footer.dart';
import '../share/expandabletextt.dart';

import 'cuibt/reels_cuibt.dart';
import 'cuibt/reels_state.dart';
import 'edit_reel_dialog.dart';
import 'package:damarota_new/generated/l10n.dart';

class ReelsScreen extends StatefulWidget {
  final bool? isvisitor;
  final String profileUserId;
  final ReelsCubit? externalCubit;
  const ReelsScreen({
    Key? key,
    this.isvisitor = false,
    required this.profileUserId,
    this.externalCubit,
  });

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  ReelsCubit? _ownedCubit;
  ReelsCubit get _reelsCubit => widget.externalCubit ?? _ownedCubit!;

  @override
  void initState() {
    super.initState();
    if (widget.externalCubit == null) {
      _ownedCubit = ReelsCubit(Dio())..fetchReels(widget.profileUserId);
    }
  }

  @override
  void dispose() {
    _ownedCubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _reelsCubit,
      child: BlocConsumer<ReelsCubit, ReelsState>(
        listener: (context, state) {
          if (state is ReelsError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is ReelsLoading ||
              state is ReelsInitial ||
              state is ReelsDeleting) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReelsLoaded) {
            final reels = state.reels;

            context.read<LikeReelStoryCubit>().initializeFromReels(reels);

            if (reels.isEmpty) {
              return Center(child: Text(S.of(context).noReelsAvailable));
            }

            return ListView.builder(
              itemCount: reels.length,
              itemBuilder: (context, index) {
                final reel = reels[index];
                return _buildReelCard(context, reel, reels, index);
              },
            );
          } else if (state is ReelsError) {
            return Center(
              child: Text(
                S.of(context).connectionErrorWithMessage(state.message),
              ),
            );
          } else {
            return const SizedBox();
          }
        },
      ),
    );
  }

  Widget _buildReelCard(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    final bool isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      child: Container(
        width: double.infinity,
        height: isPortrait ? 250.h : 500.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: const LinearGradient(
            colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA67F62).withValues(alpha: 0.35),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(1.5.r),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11.r),
            child: Stack(
              children: [
                // محتوى الفيديو (الصورة المصغرة)
                Positioned.fill(
                  child: _buildReelMedia(context, reel, reels, index),
                ),

                // top gradient scrim
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.55),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // view count badge
                Positioned(
                  top: 10.h,
                  left: 10.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFD2B095),
                          Color(0xFFB49076),
                          Color(0xFFA67F62),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFA67F62).withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.remove_red_eye,
                          size: 12,
                          color: Colors.black,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          reel.reel.viewCount! >= 1000
                              ? "${(reel.reel.viewCount! / 1000).toStringAsFixed(1)}k"
                              : reel.reel.viewCount.toString(),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // options button (owner only)
                if (widget.isvisitor == false)
                  Positioned(
                    top: 6.h,
                    right: 6.w,
                    child: InkWell(
                      onTap: () => _showReelOptions(context, reel, index),
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFD2B095),
                              Color(0xFFB49076),
                              Color(0xFFA67F62),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFA67F62,
                              ).withValues(alpha: 0.4),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.more_vert,
                          color: Colors.black,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ),

                // bottom gradient scrim
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 90.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // story text
                Positioned(
                  bottom: 50.h,
                  left: 30.w,
                  right: 10.w,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ExpandableText(text: reel.reel.storyText),
                    ),
                  ),
                ),

                // footer
                ReelFooterWidget(
                  uId: uId!,
                  reel: reel,
                  iscard: true,
                  isprofile: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReelMedia(
    BuildContext context,
    Reel reel,
    List<Reel> reels,
    int index,
  ) {
    String videoUrl = "${ApiConstants.imageApi}${reel.reel.reelsPath}";
    return FutureBuilder<Uint8List?>(
      // future: getThumbnail(videoUrl),
      future: ThumbnailCacheService.getThumbnail(videoUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        } else if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data == null) {
          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
            ),
          );
        } else {
          return GestureDetector(
            onTap: () async {
              Navigator.pushNamed(
                context,
                Routes.userReelViewscreen,
                arguments: {
                  'allReels': reels,
                  'initialIndex': index,
                  'isvisitor': widget.isvisitor,
                },
              );
            },
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          );
        }
      },
    );
  }

  void _showReelOptions(BuildContext context, Reel reel, int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 10.h, bottom: 16.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFD2B095),
                      Color(0xFFB49076),
                      Color(0xFFA67F62),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFFA67F62)),
                title: Text(S.of(context).editReel),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showEditReelDialog(context, reel);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  S.of(context).deleteReel,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _deleteReelDialog(context, reel, index);
                },
              ),
              // ── Save Video ─────────────────────────────────────────
              ListTile(
                leading: const Icon(
                  Icons.download_rounded,
                  color: Color(0xFFA67F62),
                ),
                title: const Text('Save Trend Video'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final videoUrl =
                      '${ApiConstants.imageApi}${reel.reel.reelsPath}';
                  await PostImageSaver.saveVideoFromUrl(
                    videoUrl,
                    'trend_${reel.reel.storyId}',
                  );
                },
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }

  void showEditReelDialog(BuildContext context, Reel reel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => EditReelDialogContent(
        reelId: reel.reel.storyId,
        initialTitle: reel.reel.storyText,
        initialVideoPath: reel.reel.reelsPath,
      ),
    );
  }

  void _deleteReelDialog(BuildContext context, Reel reel, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.of(context).deleteReel),
          content: Text(S.of(context).confirmDeleteReel),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await context.read<ReelsCubit>().deleteReel(
                  reel.reel.storyId,
                  uId!,
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: GetProfileCubit()..getProfile(uId!),
                      child: const ProfileScreen(),
                    ),
                  ),
                );
              },
              child: Text(
                S.of(context).delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<Uint8List?> getThumbnail(String videoUrl) async {
    try {
      final thumb = await VideoThumbnail.thumbnailData(
        video: videoUrl,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        maxHeight: 400,
        quality: 75,
      );
      return thumb;
    } catch (e) {
      print("Error generating thumbnail: $e");
      return null;
    }
  }
}
