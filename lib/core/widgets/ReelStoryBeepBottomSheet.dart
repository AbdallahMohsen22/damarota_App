import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/reusableborderedimage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../features/like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import '../../features/myfollowing/model/FollowedUser.dart';
import '../GeneralService/follow_service.dart';
import '../networking/api_constants.dart';
import '../shared_constants.dart';
import '../theming/gradientscolor.dart';

class ReelStoryBeepBottomSheet extends StatefulWidget {
  final String userId;
  final int storyId;
  final LikeReelStoryCubit likeReelStoryCubit;

  const ReelStoryBeepBottomSheet({
    required this.userId,
    required this.storyId,
    required this.likeReelStoryCubit,
    super.key,
  });

  @override
  State<ReelStoryBeepBottomSheet> createState() =>
      _ReelStoryBeepBottomSheetState();
}

class _ReelStoryBeepBottomSheetState extends State<ReelStoryBeepBottomSheet> {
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
    final service = FollowService(Dio());
    final list = await service.getMyFollowingWithBeepStatus(
      widget.userId,
      widget.storyId,
    );
    setState(() {
      allFollowing = list;
      filteredFollowing = list;
    });
  }

  void _filterFollowing() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredFollowing = allFollowing.where((user) {
        final fullName = '${user.firstName} ${user.lastName}'.toLowerCase();
        return fullName.contains(query);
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
                "Tag your friend for the Trend/Story!",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                ),
              ),
              const SizedBox(height: 12),
              // TextField(
              //   controller: _searchController,
              //   style: theme.textTheme.bodyMedium,
              //   decoration: InputDecoration(
              //     hintText: 'Search for your friend\'s name...',
              //     prefixIcon:  Icon(Icons.search, color: ColorsManager.deepGold(context)),
              //     filled: true,
              //     fillColor: ColorsManager.moreLightGray(context),
              //     contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              //     border: OutlineInputBorder(
              //       borderRadius: BorderRadius.circular(12),
              //       borderSide: BorderSide.none,
              //     ),
              //   ),
              // ),
              TextField(
                controller: _searchController,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Search for your friend\'s name...',
                  prefixIcon: Icon(
                    Icons.search,
                    color: ColorsManager.deepGold(context),
                  ),
                  filled: true,
                  fillColor: ColorsManager.moreLightGray(context),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),

                  // بوردر عند الوضع الطبيعي (غير مفعّل)
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide(
                      color: ColorsManager.deepGold(
                        context,
                      ), // لون البوردر الخارجي
                      width: 1.5,
                    ),
                  ),

                  // بوردر عند التركيز (عند النقر على الحقل)
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide(
                      color: ColorsManager.deepGold(
                        context,
                      ), // يمكنك تغييره للون أغمق أو مختلف عند التركيز
                      width: 2,
                    ),
                  ),

                  // يمكن إزالة هذا إذا لم يكن ضروريًا:
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide
                        .none, // سيتم تجاوزه من قبل enabled/focused borders
                  ),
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
                          print(
                            "index.............${index}....user...${user}.....isSelected....${isSelected}...",
                          );
                          return ListTile(
                            // leading: CircleAvatar(
                            //   radius: 22,
                            //   backgroundImage: NetworkImage(
                            //     '${ApiConstants.imageApi}${user.imageLogo ?? ''}',
                            //   ),
                            // ),
                            // title: Text(
                            //   '${user.firstName} ${user.lastName}',
                            //   style: theme.textTheme.bodyLarge?.copyWith(
                            //     fontWeight: FontWeight.w500,
                            //     color: user.isBeeped ? ColorsManager.moreLightGray(context) : null,
                            //   ),
                            // ),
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
                                color: user.isBeeped
                                    ? Colors.grey.shade800
                                    : null,
                              ),
                            ),
                            subtitle: user.isBeeped
                                ? const Text(
                                    'already been tagged',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  )
                                : null,
                            trailing: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: ColorsManager.deepGold(context),
                                  )
                                : null,
                            tileColor: user.isBeeped
                                ? Colors.grey
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                            onTap: () {
                              if (user.isBeeped) {
                                Constants.showToast(
                                  msg:
                                      "🚫 This user has already been tagged in this story",
                                );
                                return;
                              }
                              setState(() {
                                selectedUserId = user.id;
                                print(
                                  '✅ Selected for beep: ${user.id} → ${user.firstName} ${user.lastName}',
                                );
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

                    // إخفاء العداد (counter) بطريقة نظيفة
                    counterText: '',

                    // بوردر افتراضي عند الوضع العادي
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide(
                        color: ColorsManager.deepGold(context), // لون البوردر
                        width: 1.5,
                      ),
                    ),

                    // بوردر عند التركيز
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide(
                        color: ColorsManager.deepGold(
                          context,
                        ), // يمكن تغييره عند التركيز
                        width: 2,
                      ),
                    ),

                    // اختياري، يمكن حذفه
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                // TextField(
                //   controller: _descriptionController,
                //   maxLength: 20,
                //   decoration: InputDecoration(
                //     labelText: 'Optional message',
                //     filled: true,
                //     fillColor: ColorsManager.moreLightGray(context),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //       borderSide: BorderSide.none,
                //     ),
                //     counterStyle: const TextStyle(height: 0), // hides counter
                //   ),
                // ),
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
                          final description = _descriptionController.text
                              .trim();
                          final finalDescription = description.isNotEmpty
                              ? description
                              : 'Sent you a beep!';

                          await widget.likeReelStoryCubit.addBeep(
                            userId: widget.userId,
                            postId: widget.storyId,
                            userMentionId: selectedUserId!,
                            description: finalDescription,
                          );
                          Navigator.pop(context);
                        },

                  icon: const Icon(Icons.send),
                  label: const Text('Beep Now', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 24,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),

                  // style: ElevatedButton.styleFrom(
                  //   backgroundColor: selectedUserId == null
                  //       ? ColorsManager.moreLightGray(context)
                  //       : ColorsManager.deepGold(context),
                  //   foregroundColor: Colors.white,
                  //   padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  //   shape: RoundedRectangleBorder(
                  //     borderRadius: BorderRadius.circular(12),
                  //   ),
                  // ),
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
