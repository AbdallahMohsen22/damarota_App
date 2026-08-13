import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../../core/helpers/spacing.dart';
import '../../../../../../../../core/networking/api_constants.dart';
import '../../../../../../../../core/theming/colors.dart';
import '../../../../../../../../core/theming/gradientscolor.dart';
import '../../../../../../../../core/theming/styles.dart';
import '../../../../../../../../core/widgets/reusableborderedimage.dart';
import '../../../../../../../../generated/assets.dart';
import '../../../../../../../my_today_motors/cuibt/today_motor_cuibt.dart';
import '../../../../../../../post/model/post_model.dart';
import 'expanded_post_view.dart';
import 'package:damarota_new/generated/l10n.dart';

class TodayMotorsScreen extends StatefulWidget {
  final int subcatid;
  final String? userid;
  final String? businessGate;
  final int? initialIndex;
  final int? initialPostId;

  const TodayMotorsScreen({
    super.key,
    required this.subcatid,
    required this.userid,
    required this.businessGate,
    this.initialIndex,
    this.initialPostId,
  });

  @override
  State<TodayMotorsScreen> createState() => _TodayMotorsScreenState();
}

class _TodayMotorsScreenState extends State<TodayMotorsScreen> {
  bool _showListView = false;
  int _startIndex = 0;
  PageController? _pageController;
  int _currentPostIndex = 0;
  bool _isSortedByNewest = true;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadTodayMotors();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _loadTodayMotors({bool forceRefresh = false}) async {
    await TodayMotorCubit.get(context).getAllTodayMotor(
      subCatId: widget.subcatid,
      userId: (widget.userid != null && widget.userid!.isNotEmpty)
          ? widget.userid
          : null,
      businessGate: widget.businessGate,
      forceRefresh: forceRefresh,
    );
  }

  void sortPostsByDate(List<Post> posts) {
    posts.sort((a, b) {
      DateTime dateA = DateTime(1970), dateB = DateTime(1970);
      try {
        if (a.post?.createdAt != null)
          dateA = DateTime.parse(a.post!.createdAt!);
      } catch (_) {}
      try {
        if (b.post?.createdAt != null)
          dateB = DateTime.parse(b.post!.createdAt!);
      } catch (_) {}
      return _isSortedByNewest
          ? dateB.compareTo(dateA)
          : dateA.compareTo(dateB);
    });
  }

  void _initPageController(int count, {int initialPage = 0}) {
    _pageController?.dispose();
    _pageController = PageController(initialPage: initialPage);
    _currentPostIndex = initialPage;
  }

  String _elapsedTime(String? createdAt) {
    if (createdAt == null) return '';
    try {
      final postTime = DateTime.parse(createdAt).add(const Duration(hours: 3));
      final diff = DateTime.now().difference(postTime);

      if (diff.inDays >= 1) {
        return diff.inDays == 1
            ? S.of(context).elapsedOneDay
            : S.of(context).elapsedDays(diff.inDays);
      } else if (diff.inHours >= 1) {
        return diff.inHours == 1
            ? S.of(context).elapsedOneHour
            : S.of(context).elapsedHours(diff.inHours);
      } else if (diff.inMinutes >= 1) {
        return diff.inMinutes == 1
            ? S.of(context).elapsedOneMinute
            : S.of(context).elapsedMinutes(diff.inMinutes);
      }
      return S.of(context).elapsedJustNow;
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Check global refresh flag every build cycle
    if (TodayMotorCubit.needsGlobalRefresh) {
      TodayMotorCubit.needsGlobalRefresh = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadTodayMotors(forceRefresh: true);
      });
    }

    return BlocBuilder<TodayMotorCubit, TodayMotorStates>(
      builder: (context, state) {
        final isLoading = state is TodayMotorLoading;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: _showListView
              ? null
              : AppBar(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  elevation: 0,
                  titleSpacing: 0,
                  title: Text(
                    S.of(context).turbosList,
                    style: TextStyles.font15BlackBold(context),
                  ),
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    GestureDetector(
                      onTap: () => setState(
                        () => _isSortedByNewest = !_isSortedByNewest,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isSortedByNewest
                                ? S.of(context).sortNewest
                                : S.of(context).sortOldest,
                            style: TextStyles.font10BlackBold(context),
                          ),
                          SizedBox(width: 4.w),
                          Image.asset(
                            Assets.imagesSort,
                            height: 24.h,
                            width: 24.w,
                            color: ColorsManager.deepGold(context),
                          ),
                        ],
                      ),
                    ),
                    horizontalSpace(12),
                  ],
                ),
          body: Builder(
            builder: (context) {
              if (isLoading) {
                return const Center(child: CupertinoActivityIndicator());
              }
              if (state is TodayMotorError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.error),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: _loadTodayMotors,
                        child: Text(S.of(context).retry),
                      ),
                    ],
                  ),
                );
              }
              if (state is TodayMotorLoaded) {
                if (state.posts.isEmpty) return _buildEmptyState();

                final sortedPosts = [...state.posts];
                sortPostsByDate(sortedPosts);

                if ((widget.initialPostId != null ||
                        widget.initialIndex != null) &&
                    !_showListView &&
                    !_hasInitialized) {
                  _hasInitialized = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    int idx = 0;
                    if (widget.initialPostId != null) {
                      final f = sortedPosts.indexWhere(
                        (p) => p.post?.id == widget.initialPostId,
                      );
                      if (f != -1) idx = f;
                    } else if (widget.initialIndex != null) {
                      idx = widget.initialIndex! < sortedPosts.length
                          ? widget.initialIndex!
                          : 0;
                    }
                    setState(() {
                      _startIndex = idx;
                      _showListView = true;
                    });
                    _initPageController(sortedPosts.length, initialPage: 0);
                  });
                  return _buildPostsGrid(sortedPosts);
                }

                if (_showListView) return _buildPostsListView(sortedPosts);
                return _buildPostsGrid(sortedPosts);
              }
              return const Center(child: CupertinoActivityIndicator());
            },
          ),
        );
      },
    );
  }

  Widget _buildPostsGrid(List<Post> posts) {
    if (posts.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: () => _loadTodayMotors(forceRefresh: true),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GestureDetector(
              onTap: () => _openListAt(posts, 0),
              child: _buildHeroCard(context, posts[0]),
            ),
          ),
          if (posts.length > 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: ColorsManager.deepGold(context),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      S.of(context).turbosList,
                      style: TextStyles.font13BlackBold(context),
                    ),
                    const Spacer(),
                    Text(
                      '${posts.length} ${S.of(context).turbos}',
                      style: TextStyles.font10BlackBold(context).copyWith(
                        // color: ColorsManager.deepGold(context),
                        foreground: ColorsManager.deepGoldPaint(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (posts.length > 1)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final postIndex = index + 1;
                  return GestureDetector(
                    onTap: () => _openListAt(posts, postIndex),
                    child: _buildSmallCard(context, posts[postIndex]),
                  );
                }, childCount: posts.length - 1),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6.w,
                  mainAxisSpacing: 6.h,
                  childAspectRatio: 0.68,
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
        ],
      ),
    );
  }

  void _openListAt(List<Post> posts, int index) {
    setState(() {
      _startIndex = index;
      _showListView = true;
    });
    _initPageController(posts.length, initialPage: 0);
  }

  Widget _buildHeroCard(BuildContext context, Post post) {
    final screenWidth = MediaQuery.of(context).size.width;
    final heroHeight = screenWidth * 0.75;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elapsed = _elapsedTime(post.post?.createdAt);

    return Container(
      margin: EdgeInsets.all(8.w),
      height: heroHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl:
                  "${ApiConstants.imageApi}${post.post?.images?.first ?? ''}",
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: ColorsManager.softGold(context).withValues(alpha: 0.2),
              ),
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey.shade300,
                child: const Icon(
                  Icons.broken_image,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                    stops: const [0.45, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12.h,
              right: 12.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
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
                      Icons.directions_car,
                      size: 12.sp,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      post.post?.carMake ?? S.of(context).motor,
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
            if (post.post?.feature == true)
              Positioned(
                top: 12.h,
                left: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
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
            Positioned(
              bottom: 28.h,
              left: 12.w,
              right: 12.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${post.post?.carMake ?? ''} ${post.post?.carModel ?? ''} ${post.post?.modelYear?.toInt() ?? ''}'
                        .trim(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(color: Colors.black, blurRadius: 4),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      ReusableBorderedImage(
                        imageUrl:
                            "${ApiConstants.imageApi}${post.user?.imageLogo ?? ''}",
                        size: 28,
                        iccard: true,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          post.user?.userName ?? '',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            shadows: const [
                              Shadow(color: Colors.black, blurRadius: 4),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // ✅ view count + elapsed time
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 3.h),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          '${post.post?.countView ?? 0}',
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
                      elapsed,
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
    );
  }

  Widget _buildSmallCard(BuildContext context, Post post) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elapsed = _elapsedTime(post.post?.createdAt);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl:
                  "${ApiConstants.imageApi}${post.post?.images?.first ?? ''}",
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: ColorsManager.softGold(context).withValues(alpha: 0.15),
              ),
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey.shade300,
                child: const Icon(
                  Icons.broken_image,
                  size: 24,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.6),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 5.h,
              right: 5.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  post.post?.carMake ?? '',
                  style: TextStyle(color: Colors.white, fontSize: 7.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Positioned(
              bottom: 18.h,
              left: 5.w,
              right: 5.w,
              child: Row(
                children: [
                  ReusableBorderedImage(
                    imageUrl:
                        "${ApiConstants.imageApi}${post.user?.imageLogo ?? ''}",
                    size: 18,
                    iccard: true,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      post.user?.userName ?? '',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.sp,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 3),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // ✅ view count + elapsed time
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.remove_red_eye,
                          color: Colors.white,
                          size: 9.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '${post.post?.countView ?? 0}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 7.sp,
                            fontWeight: FontWeight.w500,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      elapsed,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 7.sp,
                        fontWeight: FontWeight.w500,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 3,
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
    );
  }

  Widget _buildPostsListView(List<Post> posts) {
    final postsToShow = [
      ...posts.sublist(_startIndex),
      ...posts.sublist(0, _startIndex),
    ];

    _pageController ??= PageController(initialPage: 0);

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          physics: const BouncingScrollPhysics(),
          itemCount: postsToShow.length,
          onPageChanged: (index) {
            setState(() => _currentPostIndex = index);
          },
          itemBuilder: (context, index) {
            return SafeArea(
              child: ExpandedPostView(
                postHight: MediaQuery.of(context).size.height,
                postModel: postsToShow[index],
                index: index,
                listLenth: postsToShow.length,
                postsToShow: postsToShow,
                isFullPage: true,
                key: ValueKey(postsToShow[index].post?.id),
                onBack: () {
                  setState(() {
                    _showListView = false;
                    _startIndex = 0;
                    _currentPostIndex = 0;
                  });
                },
                // ✅ FIX: forward boundary-overscroll swipes from the inner
                // scroll view of each Turbo item to the outer vertical
                // PageView, so swiping up/down at the very top/bottom of a
                // Turbo item moves to the next/previous item, matching
                // Stories/Reels behavior.
                onSwipeToNext: () {
                  if (_pageController != null &&
                      _pageController!.hasClients &&
                      index < postsToShow.length - 1) {
                    _pageController!.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
                onSwipeToPrevious: () {
                  if (_pageController != null &&
                      _pageController!.hasClients &&
                      index > 0) {
                    _pageController!.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 64.sp,
            color: ColorsManager.deepGold(context).withValues(alpha: 0.5),
          ),
          SizedBox(height: 16.h),
          Text(
            S.of(context).noMotorsAvailableToday,
            style: TextStyle(
              fontSize: 15.sp,
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
