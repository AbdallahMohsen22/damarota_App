import 'package:damarota_new/features/post/post_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/damarota_logo.dart';
import '../../generated/l10n.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../sub_categories/sub_category_screen.dart';
import 'cuibt/today_motor_cuibt.dart';

/// all posts for add today motors

class AddTodayMotors extends StatefulWidget {
  const AddTodayMotors({super.key});

  @override
  State<AddTodayMotors> createState() => _AddTodayMotorsState();
}

class _AddTodayMotorsState extends State<AddTodayMotors> {
  @override
  void initState() {
    super.initState();
    if (uId != null) {
      context.read<AddTodayMotorCubit>().fetchPosts(uId!);
    }
  }

  Future<void> _refreshPosts() async {
    if (uId != null) {
      await context.read<AddTodayMotorCubit>().fetchPosts(uId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddTodayMotorCubit, AddTodayMotorStates>(
      listener: (context, state) {
        if (state is AddTodayMotorSuccess) {
          Constants.showToast(
            msg: S.of(context).addedToTurboSuccess,
            gravity: ToastGravity.BOTTOM,
          );

          final profileCubit = context.read<GetProfileCubit>();
          final user = profileCubit.userProfile;
          if (user != null) {
            final newCount = (user.countPostToday ?? 0) + 1;
            profileCubit.updateTodayCount(countToday: newCount);
          }
        } else if (state is AddTodayMotorError) {
          final error = state.error;
          String userMessage;

          if (error.contains("already added to Today Motor")) {
            userMessage = S.of(context).postAlreadyInTurbo;
          } else if (error.contains("Post not found")) {
            userMessage = S.of(context).postNotEligibleForTurbo;
          } else {
            userMessage = S.of(context).failedToAddToTurbo;
          }

          Constants.showToast(
            msg: userMessage,
            gravity: ToastGravity.CENTER,
            color: Colors.orange,
          );
        }
      },
      child: WillPopScope(
        // onWillPop: () async {
        //   Navigator.pushReplacement(
        //     context,
        //     MaterialPageRoute(
        //       builder: (context) => BlocProvider.value(
        //         value: context.read<GetProfileCubit>(),
        //         child: const ProfileScreen(),
        //       ),
        //     ),
        //   );
        //   return false;
        // },
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: Theme.of(context).primaryColor,
              ),
              color: Colors.black,
              // onPressed: () {
              //   Navigator.pushReplacement(
              //     context,
              //     MaterialPageRoute(
              //       builder: (context) => BlocProvider.value(
              //         value: context.read<GetProfileCubit>(),
              //         child: const ProfileScreen(),
              //       ),
              //     ),
              //   );
              // },
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [DamarotaAppBarfullLogo(withouttext: true)],
            ),
            centerTitle: true,
            actions: const [SizedBox(width: 48)],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    backgroundColor: ColorsManager.mainBlue(context),
                    onRefresh: _refreshPosts,
                    child: BlocBuilder<AddTodayMotorCubit, AddTodayMotorStates>(
                      builder: (context, state) {
                        final cubit = AddTodayMotorCubit.get(context);
                        final posts = cubit.posts;

                        if (state is AddTodayMotorPostsLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (posts.isEmpty) {
                          return Center(
                            child: Text(
                              S.of(context).noPostsFoundTurbo,
                              style: TextStyles.font13BlackBold(context),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            final post = posts[index];
                            return Stack(
                              children: [
                                // ── PostView (non-interactive) ──────────────
                                BlocProvider(
                                  create: (_) => PostThumbnailCubit(dio),
                                  child: PostView(
                                    index: index,
                                    listLenth: posts.length,
                                    postModel: post,
                                    isTurbo: true,
                                    postsToShow: posts,
                                  ),
                                ),

                                // ── Semi-transparent overlay — tap to add turbo ──
                                Positioned.fill(
                                  child: GestureDetector(
                                    onTap: () => showAddToTurboDialog(
                                      context,
                                      post.post?.id,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showAddToTurboDialog(BuildContext context, int? postId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(dialogContext).scaffoldBackgroundColor,
          title: Text(
            S.of(dialogContext).addToTurbo,
            style: TextStyles.bfontpostcardetailsgold(dialogContext),
          ),
          content: Text(S.of(dialogContext).confirmAddToTurbo),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                S.of(dialogContext).cancel,
                style: TextStyle(
                  foreground: ColorsManager.deepGoldPaint(dialogContext),
                ),
              ),
            ),
            BlocBuilder<AddTodayMotorCubit, AddTodayMotorStates>(
              builder: (context, state) {
                final cubit = AddTodayMotorCubit.get(context);
                final isLoading = state is AddTodayMotorLoading;

                return Container(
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
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: isLoading
                        ? null
                        : () {
                            if (postId != null && uId != null) {
                              cubit.addPostToToday(
                                postId: postId,
                                userId: uId!,
                              );
                              Navigator.pop(dialogContext);
                            }
                          },
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            S.of(context).confirm,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
