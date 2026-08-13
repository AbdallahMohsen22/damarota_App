import 'dart:math';

import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/features/home/widgets/platform_statistics_sidgets/platdormpost_widget.dart';
import 'package:damarota_new/features/home/widgets/platform_statistics_sidgets/platformcomminity_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/helpers/skeleton_box.dart';
import '../../../core/theming/styles.dart';
import '../../statistics/cuibt/statistics_cuibt.dart';
import '../../statistics/model/statistics_model.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StatisticsCubit>().fetchStatistics(uId!);
  }

  // ── SKELETON: stat tile placeholder ──────────────────────────
  Widget _buildStatTileSkeleton({bool flexible = false}) {
    final tile = Container(
      width: flexible ? null : 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: SkeletonBox(
        width: flexible ? double.infinity : 90,
        height: 80,
        borderRadius: 12,
      ),
    );
    return flexible ? Flexible(child: tile) : tile;
  }

  // ── SKELETON: section card placeholder ───────────────────────
  Widget _buildSectionSkeleton({
    required int tileCount,
    bool flexible = false,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 140, height: 18, borderRadius: 6),
            const SizedBox(height: 12),
            Row(
              children: List.generate(
                tileCount,
                (_) => _buildStatTileSkeleton(flexible: flexible),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SKELETON: community bar chart placeholder ─────────────────
  Widget _buildCommunitySkeleton() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 160, height: 18, borderRadius: 6),
            const SizedBox(height: 12),
            ...List.generate(
              5,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SkeletonBox(width: 8, height: 8, borderRadius: 4),
                    const SizedBox(width: 8),
                    SkeletonBox(width: 100, height: 11, borderRadius: 5),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SkeletonBox(
                        width: double.infinity,
                        height: 6,
                        borderRadius: 3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SkeletonBox(width: 30, height: 11, borderRadius: 5),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SKELETON: Posts & Turbos grid placeholder ─────────────────
  Widget _buildPostGridSkeleton() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 130, height: 18, borderRadius: 6),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 7,
                mainAxisSpacing: 7,
                childAspectRatio: 0.9,
              ),
              itemCount: 10,
              itemBuilder: (_, __) => SkeletonBox(
                width: double.infinity,
                height: double.infinity,
                borderRadius: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Full skeleton layout for statistics page ──────────────────
  Widget _buildFullSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // General Statistics — 4 flexible tiles
          _buildSectionSkeleton(tileCount: 4, flexible: true),
          // Community bar chart
          _buildCommunitySkeleton(),
          const SizedBox(height: 5),
          // Posts & Turbos grid
          _buildPostGridSkeleton(),
          const SizedBox(height: 5),
          // Trends section (horizontal scroll, fixed width tiles)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 5,
            margin: const EdgeInsets.symmetric(vertical: 8),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 160, height: 18, borderRadius: 6),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        6,
                        (_) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: SkeletonBox(
                            width: 90,
                            height: 80,
                            borderRadius: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Stock — 3 flexible tiles
          _buildSectionSkeleton(tileCount: 3, flexible: true),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<StatisticsCubit, StatisticsState>(
        listener: (context, state) {},
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          // ── SKELETON shown while statistics are loading ──
          if (state is StatisticsLoading) {
            return _buildFullSkeleton();
          } else if (state is StatisticsError) {
            return Center(
              child: Text(
                S.of(context).errorWithMessage(state.error),
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (state is StatisticsLoaded) {
            final Statistics stats = state.statistics;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── General Statistics ──────────────────────────────
                  // 4 tiles, no horizontal scroll needed — uses Flexible
                  _buildSection(
                    context: context,
                    title: S.of(context).statsGeneralStatistics,
                    child: Row(
                      children: [
                        _buildStatTile(
                          title: S.of(context).statsVisitors,
                          value: '${stats.users!.countVisitor!}',
                          progress: 0.7,
                          icon: Icons.visibility,
                          context: context,
                          flexible: true,
                        ),
                        _buildStatTile(
                          title: S.of(context).followersTab,
                          value: '${stats.users!.countFollower!}',
                          progress: 0.7,
                          icon: Icons.people,
                          context: context,
                          flexible: true,
                        ),
                        _buildStatTile(
                          title: S.of(context).statsSubscribers,
                          value: '${stats.users!.countSubscriber!}',
                          progress: 0.7,
                          icon: Icons.group,
                          context: context,
                          flexible: true,
                        ),
                        _buildStatTile(
                          title: S.of(context).statsRating,
                          value: '${stats.users!.countEvaluation!}',
                          progress: 0.7,
                          icon: Icons.star,
                          context: context,
                          flexible: true,
                        ),
                      ],
                    ),
                  ),

                  // ── Platform Community ──────────────────────────────
                  _buildSection(
                    context: context,
                    title: '',
                    child: PlatformCommWidget(stats: stats),
                  ),

                  const SizedBox(height: 5),

                  // ── Posts & Turbos ──────────────────────────────────
                  PlatformPostWidget(platformpost: stats.posts!),

                  const SizedBox(height: 5),

                  // ── Trends ─────────────────────────────────────────────────
                  _buildSection(
                    context: context,
                    title: S.of(context).statsTrends,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildStatTile(
                            title: S.of(context).call,
                            value: '${stats.reels!.countCallReels!}',
                            progress: _safeProgress(
                              stats.reels!.countCallReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.phone,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).like,
                            value: '${stats.reels!.countLikeReels!}',
                            progress: _safeProgress(
                              stats.reels!.countLikeReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.thumb_up,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).share,
                            value: '${stats.reels!.countShareReels!}',
                            progress: _safeProgress(
                              stats.reels!.countShareReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.share,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).beep,
                            value: '${stats.reels!.countBeepReels!}',
                            progress: _safeProgress(
                              stats.reels!.countBeepReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.notifications,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).send,
                            value: '${stats.reels!.countWhatsAppReels!}',
                            progress: _safeProgress(
                              stats.reels!.countWhatsAppReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.send,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).views,
                            value: '${stats.reels!.countViewReels!}',
                            progress: _safeProgress(
                              stats.reels!.countViewReels!.toDouble(),
                              stats.reels!.countReels!.toDouble(),
                            ),
                            icon: Icons.visibility,
                            context: context,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // ── Flashs ─────────────────────────────────────────────────
                  _buildSection(
                    context: context,
                    title: S.of(context).statsFlashs,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildStatTile(
                            title: S.of(context).call,
                            value: '${stats.story!.countStoryCall!}',
                            progress: _safeProgress(
                              stats.story!.countStoryCall!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.phone,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).like,
                            value: '${stats.story!.countLikeStory!}',
                            progress: _safeProgress(
                              stats.story!.countLikeStory!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.thumb_up,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).share,
                            value: '${stats.story!.countStoryShare!}',
                            progress: _safeProgress(
                              stats.story!.countStoryShare!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.share,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).beep,
                            value: '${stats.story!.countStoryBeep!}',
                            progress: _safeProgress(
                              stats.story!.countStoryBeep!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.notifications,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).send,
                            value: '${stats.story!.countStoryWhatsApp!}',
                            progress: _safeProgress(
                              stats.story!.countStoryWhatsApp!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.send,
                            context: context,
                          ),
                          _buildStatTile(
                            title: S.of(context).views,
                            value: '${stats.story!.countViewStory!}',
                            progress: _safeProgress(
                              stats.story!.countViewStory!.toDouble(),
                              stats.story!.countStory!.toDouble(),
                            ),
                            icon: Icons.visibility,
                            context: context,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Stock — 3 tiles, no horizontal scroll ───────────
                  _buildSection(
                    context: context,
                    title: S.of(context).statsStock,
                    child: Row(
                      children: [
                        _buildStatTile(
                          title: S.of(context).statsAdds,
                          value: '${stats.posts!.countPosts}',
                          progress: 1.0,
                          icon: Icons.directions_car,
                          context: context,
                          flexible: true,
                        ),
                        _buildStatTile(
                          title: S.of(context).statsSolds,
                          value: '${stats.posts!.countPostSold}',
                          progress: _safeProgress(
                            stats.posts!.countPostSold!.toDouble(),
                            stats.posts!.countPosts!.toDouble(),
                          ),
                          icon: Icons.directions_car_filled,
                          context: context,
                          flexible: true,
                        ),
                        _buildStatTile(
                          title: S.of(context).available,
                          value: '${stats.posts!.availablePost}',
                          progress: _safeProgress(
                            stats.posts!.availablePost!.toDouble(),
                            stats.posts!.countPosts!.toDouble(),
                          ),
                          icon: Icons.car_rental,
                          context: context,
                          flexible: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Center(child: Text(S.of(context).noDataAvailable));
          }
        },
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────

  double _safeProgress(double numerator, double denominator) {
    if (denominator == 0) return 0.0;
    return (numerator / denominator).clamp(0.0, 1.0);
  }

  Widget _buildStatTile({
    required String title,
    required String value,
    required double progress,
    required IconData icon,
    required BuildContext context,
    bool flexible = false,
  }) {
    final tile = Container(
      width: flexible ? null : 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA67F62).withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyles.numbers(
                        context,
                      ).copyWith(color: Colors.black, fontSize: 18),
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ),
              Icon(icon, size: 18, color: Colors.black),
            ],
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOut,
            builder: (context, val, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 3,
                  backgroundColor: Colors.black.withOpacity(0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Colors.black54,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );

    return flexible ? Flexible(child: tile) : tile;
  }

  Widget _buildSection({
    String? title,
    required Widget child,
    required BuildContext context,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null && title.isNotEmpty) ...[
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
