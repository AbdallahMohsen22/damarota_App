import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/theming/colors.dart';
import 'package:damarota_new/generated/l10n.dart';

import '../../../../../../core/theming/styles.dart';

class StatisticsScreenPro extends StatelessWidget {
  final UserProfile profile;
  final bool isfollower;

  const StatisticsScreenPro({
    super.key,
    required this.profile,
    this.isfollower = false,
  });

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _tileBoxShadow = [
    BoxShadow(color: Color(0x40A67F62), blurRadius: 6, offset: Offset(0, 2)),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Community ──────────────────────────────────────────
          _buildSection(
            context: context,
            title: S.of(context).yourCommunity,
            child: Row(
              children: [
                _buildStatTile(
                  context: context,
                  title: S.of(context).followingTab,
                  value: '${profile.followedCount ?? 0}',
                  icon: Icons.people_outline_rounded,
                  flexible: true,
                ),
                if (!isfollower)
                  _buildStatTile(
                    context: context,
                    title: S.of(context).followersTab,
                    value: '${profile.followerCount ?? 0}',
                    icon: Icons.person_add_alt_1_outlined,
                    flexible: true,
                  ),
                _buildStatTile(
                  context: context,
                  title: S.of(context).friendsTab,
                  value: '${profile.followerCount ?? 0}',
                  icon: Icons.handshake_outlined,
                  flexible: true,
                ),
                _buildStatTile(
                  context: context,
                  title: S.of(context).statsVisitors,
                  value: '${profile.countVisitor ?? 0}',
                  icon: Icons.visibility_outlined,
                  flexible: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // ── Posts & Interactions ───────────────────────────────
          _buildSection(
            context: context,
            title: S.of(context).yourPosts,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 0.9,
              ),
              itemCount: _postItems(context).length,
              itemBuilder: (_, i) {
                final item = _postItems(context)[i];
                final isTablet = MediaQuery.of(context).size.shortestSide > 600;
                return _PostPill(item: item, isTablet: isTablet);
              },
            ),
          ),

          const SizedBox(height: 5),

          // ── Trends (Reels) ─────────────────────────────────────
          _buildSection(
            context: context,
            title: S.of(context).statsTrends,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _trendsOnlyItems(context)
                    .map(
                      (item) => _buildStatTile(
                        context: context,
                        title: item.label,
                        value: item.value,
                        icon: item.icon,
                        flexible: false,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          const SizedBox(height: 5),

          // ── Flash (Stories) ────────────────────────────────────
          _buildSection(
            context: context,
            title: S.of(context).statsFlashs,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _flashOnlyItems(context)
                    .map(
                      (item) => _buildStatTile(
                        context: context,
                        title: item.label,
                        value: item.value,
                        icon: item.icon,
                        flexible: false,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          const SizedBox(height: 5),

          // ── Turbo (Beep) ───────────────────────────────────────
          _buildSection(
            context: context,
            title: S.of(context).statsTurbos,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _turboOnlyItems(context)
                    .map(
                      (item) => _buildStatTile(
                        context: context,
                        title: item.label,
                        value: item.value,
                        icon: item.icon,
                        flexible: false,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          // ── Ads / Stock ────────────────────────────────────────
          if (!isfollower) ...[
            const SizedBox(height: 5),
            _buildSection(
              context: context,
              title: S.of(context).yourAdds,
              child: Row(
                children: [
                  _buildStatTile(
                    context: context,
                    title: S.of(context).totally,
                    value: '${profile.countPosts ?? 0}',
                    icon: Icons.directions_car_outlined,
                    flexible: true,
                  ),
                  _buildStatTile(
                    context: context,
                    title: S.of(context).soldAdds,
                    value: '${profile.countPostSold ?? 0}',
                    icon: Icons.directions_car_filled_outlined,
                    flexible: true,
                  ),
                  _buildStatTile(
                    context: context,
                    title: S.of(context).available,
                    value:
                        '${(profile.countPosts ?? 0) - (profile.countPostSold ?? 0)}',
                    icon: Icons.car_rental_outlined,
                    flexible: true,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // ── Trends section items ──────────────────────────────────────
  // API fields: countReels = total reels count, countReels* = reels interactions
  List<_StatItem> _trendsOnlyItems(BuildContext context) => [
    _StatItem(
      S.of(context).totally,
      '${profile.countReels ?? 0}',
      Icons.video_library_outlined,
    ),
    _StatItem(
      S.of(context).call,
      '${profile.countReelsCall ?? 0}',
      Icons.phone_outlined,
    ),
    _StatItem(
      S.of(context).like,
      '${profile.countReelsLike ?? 0}',
      Icons.favorite_border_rounded,
    ),
    _StatItem(
      S.of(context).share,
      '${profile.countReelsShare ?? 0}',
      Icons.share_outlined,
    ),
    _StatItem(
      S.of(context).whatsapp,
      '${profile.countReelsWhatsApp ?? 0}',
      Icons.send_outlined,
    ),
    _StatItem(
      S.of(context).views,
      '${profile.countReelsView ?? 0}',
      Icons.visibility_outlined,
    ),
  ];

  // ── Flash section items ───────────────────────────────────────
  // API fields: countStory = total stories count, countStory* = story interactions
  List<_StatItem> _flashOnlyItems(BuildContext context) => [
    _StatItem(
      S.of(context).totally,
      '${profile.countStory ?? 0}',
      Icons.photo_library_outlined,
    ),
    _StatItem(
      S.of(context).call,
      '${profile.countStoryCall ?? 0}',
      Icons.phone_outlined,
    ),
    _StatItem(
      S.of(context).like,
      '${profile.countStoryLike ?? 0}',
      Icons.favorite_border_rounded,
    ),
    _StatItem(
      S.of(context).share,
      '${profile.countStoryShare ?? 0}',
      Icons.share_outlined,
    ),
    _StatItem(
      S.of(context).whatsapp,
      '${profile.countStoryWhatsApp ?? 0}',
      Icons.send_outlined,
    ),
    _StatItem(
      S.of(context).views,
      '${profile.countStoryView ?? 0}',
      Icons.visibility_outlined,
    ),
  ];

  // ── Turbo section items ───────────────────────────────────────
  // Turbo = the "beep" feature attached to posts, so it uses countPost*
  List<_StatItem> _turboOnlyItems(BuildContext context) => [
    _StatItem(
      S.of(context).beep,
      '${profile.countPostBeep ?? 0}',
      Icons.notifications_outlined,
    ),
    _StatItem(
      S.of(context).whatsapp,
      '${profile.countPostWhatsApp ?? 0}',
      Icons.send_outlined,
    ),
    _StatItem(
      S.of(context).views,
      '${profile.countPostView ?? 0}',
      Icons.visibility_outlined,
    ),
  ];

  // ── Post grid items ───────────────────────────────────────────
  // All fields mapped from UserProfile which maps from getUser API response
  // NOTE: "Copy Link" tile removed — API no longer returns a copy count.
  List<_StatItem> _postItems(BuildContext context) => [
    _StatItem(
      S.of(context).call,
      '${profile.countPostCall ?? 0}',
      Icons.phone_outlined,
    ),
    _StatItem(
      S.of(context).like,
      '${profile.countPostLike ?? 0}',
      Icons.favorite_border_rounded,
    ),
    _StatItem(
      S.of(context).share,
      '${profile.countPostShare ?? 0}',
      Icons.share_outlined,
    ),
    _StatItem(
      S.of(context).beep,
      '${profile.countPostBeep ?? 0}',
      Icons.notifications_outlined,
    ),
    _StatItem(
      S.of(context).save,
      '${profile.countPostSave ?? 0}',
      Icons.bookmark_border_rounded,
    ),
    _StatItem(
      S.of(context).whatsapp,
      '${profile.countPostWhatsApp ?? 0}',
      Icons.send_outlined,
    ),
    _StatItem(
      S.of(context).views,
      '${profile.countPostView ?? 0}',
      Icons.visibility_outlined,
    ),
    _StatItem(
      S.of(context).reports,
      '${profile.countPostReport ?? 0}',
      Icons.flag_outlined,
    ),
    _StatItem('Posts', '${profile.countPosts ?? 0}', Icons.article_outlined),
  ];

  // ── Section card — exactly matches StatisticsScreen ───────────
  Widget _buildSection({
    required BuildContext context,
    required String title,
    required Widget child,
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
            if (title.isNotEmpty) ...[
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }

  // ── Stat tile — identical to StatisticsScreen._buildStatTile ──
  Widget _buildStatTile({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required bool flexible,
  }) {
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;

    final tile = Container(
      width: flexible ? null : (isTablet ? 70 : 90), // 👈 أصغر على التابلت
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: EdgeInsets.fromLTRB(
        isTablet ? 6 : 10,
        isTablet ? 6 : 10,
        isTablet ? 6 : 10,
        isTablet ? 4 : 8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: _gradient,
        boxShadow: _tileBoxShadow,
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
                child: Text(
                  value,
                  style: TextStyles.numbers(context).copyWith(
                    color: Colors.black,
                    fontSize: isTablet ? 12 : 18, // 👈
                  ),
                ),
              ),
              Icon(icon, size: isTablet ? 12 : 18, color: Colors.black), // 👈
            ],
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8 : 10.sp, // 👈 ثابت على التابلت مش .sp
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: 0.7,
              minHeight: isTablet ? 2 : 3,
              backgroundColor: Colors.black.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black54),
            ),
          ),
        ],
      ),
    );

    return flexible ? Flexible(child: tile) : tile;
  }
}

// ── Immutable data class ──────────────────────────────────────────
class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  const _StatItem(this.label, this.value, this.icon);
}

// ── Animated post pill — matches PlatformPostWidget._PostPill ─────
class _PostPill extends StatefulWidget {
  final _StatItem item;
  final bool isTablet;

  const _PostPill({required this.item, this.isTablet = false});

  @override
  State<_PostPill> createState() => _PostPillState();
}

class _PostPillState extends State<_PostPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _scale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            gradient: const LinearGradient(
              colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40A67F62),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.item.icon,
                size: widget.isTablet ? 13 : 18,
                color: Colors.black,
              ),
              const SizedBox(height: 4),
              Text(
                widget.item.value,
                style: TextStyle(
                  fontSize: widget.isTablet ? 11 : 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: widget.isTablet ? 7 : 9.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
