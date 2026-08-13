import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../generated/l10n.dart';
import '../../../statistics/model/statistics_model.dart';

// NOTE: /api/Statistics/AllStatistics no longer returns a "community"
// object at all (no followerStatistics/subscriberStatistics either), so
// there is no more per-relationship breakdown (followers of subscribers,
// friends of followers, etc.) to chart. This widget now charts the
// general "users" block instead — followers, subscribers, visitors,
// ratings, and follower-of-following — since that's what the new
// response actually provides. If you'd rather drop this section
// entirely instead of repurposing it, just remove the
// PlatformCommWidget(stats: stats) call from StatisticsScreen.
class PlatformCommWidget extends StatelessWidget {
  final Statistics stats;

  const PlatformCommWidget({super.key, required this.stats});

  static const List<Color> _dotColors = [
    Color(0xFFD2B095),
    Color(0xFFB49076),
    Color(0xFFA67F62),
  ];

  static const LinearGradient _barGradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
  );

  @override
  Widget build(BuildContext context) {
    final u = stats.users;
    if (u == null) return Center(child: Text(S.of(context).noData));

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dataMap = <String, double>{
      S.of(context).labelFollowers: (u.countFollower ?? 0).toDouble(),
      S.of(context).labelSubscribers: (u.countSubscriber ?? 0).toDouble(),
      S.of(context).labelVisitors: (u.countVisitor ?? 0).toDouble(),
      S.of(context).labelRatings: (u.countEvaluation ?? 0).toDouble(),
      S.of(context).labelFollowerOfFollowing: (u.countFollowerOfFollowing ?? 0)
          .toDouble(),
    };

    final filtered = Map<String, double>.fromEntries(
      dataMap.entries.where((e) => e.value > 0),
    );

    if (filtered.isEmpty) {
      return Center(child: Text(S.of(context).noData));
    }

    final maxVal = filtered.values.reduce(max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).platformCommunityTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge!.color,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ...List.generate(filtered.length, (i) {
          final label = filtered.keys.elementAt(i);
          final value = filtered.values.elementAt(i);
          final ratio = maxVal > 0 ? (value / maxVal).clamp(0.0, 1.0) : 0.0;
          final dotColor = _dotColors[i % _dotColors.length];

          return Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(
                  width: 140.w,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isDark
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: ratio),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (ctx, val, _) {
                      return LayoutBuilder(
                        builder: (ctx, constraints) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: Stack(
                              children: [
                                Container(
                                  height: 6,
                                  width: constraints.maxWidth,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withOpacity(0.08)
                                        : Colors.black.withOpacity(0.08),
                                  ),
                                ),
                                Container(
                                  height: 6,
                                  width: constraints.maxWidth * val,
                                  decoration: const BoxDecoration(
                                    gradient: _barGradient,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    value.toInt().toString(),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
