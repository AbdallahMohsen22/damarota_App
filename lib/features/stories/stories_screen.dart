import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/helpers/post_image_saver.dart';
import '../../core/networking/api_constants.dart';
import '../../core/routing/routes.dart';
import '../../core/shared_constants.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../share/build_story_footer.dart';
import '../share/expandabletextt.dart';
import 'cuibt/stories_cuibt.dart';
import 'cuibt/stories_state.dart';
import 'edit_story_dialog.dart';
import 'model/stories_model.dart';
import 'package:damarota_new/generated/l10n.dart';

class StoriesScreen extends StatelessWidget {
  final bool? isvisitor;
  const StoriesScreen({Key? key, this.isvisitor = false}) : super(key: key);

  // ── Brand gradient (matches MainGridItems) ───────────────────
  static const _gradientColors = [
    Color(0xFFD2B095),
    Color(0xFFB49076),
    Color(0xFFA67F62),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StoriesCubit, StoriesState>(
      listener: (context, state) {
        if (state is StoriesError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is StoriesLoading) {
          return Center(
            child: CircularProgressIndicator(color: const Color(0xFFA67F62)),
          );
        } else if (state is StoriesLoaded && state.stories.isNotEmpty) {
          final stories = state.stories;
          context.read<LikeReelStoryCubit>().initializeFromServer(stories);

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemCount: stories.length,
            itemBuilder: (context, index) {
              return _buildStoryCard(context, stories[index], index);
            },
          );
        } else if (state is StoriesError) {
          return Center(
            child: Text(S.of(context).errorWithMessage(state.message)),
          );
        } else {
          return Center(child: Text(S.of(context).noStoriesYet));
        }
      },
    );
  }

  Widget _buildStoryCard(BuildContext context, Story story, int index) {
    final bool isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      child: GestureDetector(
        onTap: () async {
          final result = await Navigator.pushNamed(
            context,
            Routes.getUserStoryView,
            arguments: {
              'userid': story.user.userId,
              'initialStoryIndex': index,
              'isvisitor': isvisitor,
            },
          );

          if (result == true) {
            context.read<GetProfileCubit>().getProfile(uId!);
          }
        },
        child: Container(
          width: double.infinity,
          height: isPortrait ? 250.h : 500.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            // Subtle gradient border effect using outer container
            gradient: const LinearGradient(
              colors: _gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFA67F62).withOpacity(0.35),
                blurRadius: 8,
                spreadRadius: 0,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(1.5.r), // thin gradient border
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11.r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Story thumbnail
                  CachedNetworkImage(
                    imageUrl:
                        "${ApiConstants.imageApi}${story.story.storyPaths?[0] ?? ''}",
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFF5EDE5),
                      child: Center(
                        child: CupertinoActivityIndicator(
                          color: const Color(0xFFA67F62),
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFF5EDE5),
                      child: const Icon(
                        Icons.error_outline,
                        size: 40,
                        color: Color(0xFFA67F62),
                      ),
                    ),
                  ),

                  // Top gradient scrim for metadata readability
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
                            Colors.black.withOpacity(0.55),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // View count badge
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
                          colors: _gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFA67F62).withOpacity(0.4),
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
                            story.story.viewCount >= 1000
                                ? "${(story.story.viewCount / 1000).toStringAsFixed(1)}k"
                                : story.story.viewCount.toString(),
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

                  // Options button (owner only)
                  if (this.isvisitor == false)
                    Positioned(
                      top: 6.h,
                      right: 6.w,
                      child: InkWell(
                        onTap: () => _showStoryOptions(context, story, index),
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: _gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFA67F62).withOpacity(0.4),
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

                  // Bottom gradient scrim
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
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Story title text
                  Positioned(
                    bottom: 50.h,
                    left: 30.w,
                    right: 10.w,
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: ExpandableText(text: story.story.storyText),
                      ),
                    ),
                  ),

                  // Footer interaction icons
                  StoryFooterWidget(story: story, uId: uId!, iscard: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showStoryOptions(BuildContext context, Story story, int index) {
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
                  gradient: const LinearGradient(colors: _gradientColors),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFFA67F62)),
                title: Text(S.of(context).editStory),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showEditStoryDialog(context, story);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  S.of(context).deleteStory,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _deleteStoryDialog(context, story, index);
                },
              ),
              // ── Save as Image ──────────────────────────────────────
              ListTile(
                leading: const Icon(
                  Icons.download_rounded,
                  color: Color(0xFFA67F62),
                ),
                title: const Text('Save Flash as Image'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final firstImage = story.story.storyPaths?.isNotEmpty == true
                      ? story.story.storyPaths![0]
                      : null;
                  if (firstImage == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No image available')),
                    );
                    return;
                  }
                  final imageUrl = '${ApiConstants.imageApi}$firstImage';
                  await PostImageSaver.saveImageFromUrl(
                    imageUrl,
                    'flash_${story.story.storyId}',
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

  void showEditStoryDialog(BuildContext context, Story story) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => EditStoryDialogContent(
        storyId: story.story.storyId,
        initialTitle: story.story.storyText ?? '',
        initialGate: story.story.gate ?? '',
        initialCondition: story.story.condition ?? '',
        initialImagePaths: story.story.storyPaths ?? [],
      ),
    );
  }

  void _deleteStoryDialog(BuildContext context, Story story, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          title: Text(S.of(context).deleteStory),
          content: Text(S.of(context).confirmDeleteStory),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                S.of(context).cancel,
                style: const TextStyle(color: Color(0xFFA67F62)),
              ),
            ),
            TextButton(
              onPressed: () async {
                await context.read<StoriesCubit>().deleteStory(
                  story.story.storyId,
                  uId!,
                );
                Navigator.pop(context);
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
}
