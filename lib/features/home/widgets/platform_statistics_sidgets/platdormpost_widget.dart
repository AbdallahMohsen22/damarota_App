import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../generated/l10n.dart';
import '../../../statistics/model/statistics_model.dart';

class PlatformPostWidget extends StatelessWidget {
  final Posts platformpost;

  const PlatformPostWidget({super.key, required this.platformpost});

  @override
  Widget build(BuildContext context) {
    // NOTE: /api/Statistics/AllStatistics no longer returns a "countCopies"
    // field at all, so the old "Copies" tile has been dropped from both
    // grids below — there's no data left to show for it.
    final postItems = <_PostItem>[
      _PostItem(
        S.of(context).labelShares,
        platformpost.countPostShare ?? 0,
        Icons.share,
      ),
      _PostItem(
        S.of(context).labelSaves,
        platformpost.countPostSave ?? 0,
        Icons.bookmark,
      ),
      _PostItem(
        S.of(context).labelLikes,
        platformpost.countPostLike ?? 0,
        Icons.favorite,
      ),
      _PostItem(
        S.of(context).labelCalls,
        platformpost.countPostCall ?? 0,
        Icons.phone,
      ),
      _PostItem(
        S.of(context).labelPosts,
        platformpost.countPosts ?? 0,
        Icons.article,
      ),
      _PostItem(
        S.of(context).labelReports,
        platformpost.countPostReport ?? 0,
        Icons.flag,
      ),
      _PostItem(
        S.of(context).labelViews,
        platformpost.countPostView ?? 0,
        Icons.visibility,
      ),
      _PostItem(
        S.of(context).labelSends,
        platformpost.countPostWhatsApp ?? 0,
        Icons.send,
      ),
      _PostItem(
        S.of(context).labelBeeps,
        platformpost.countPostBeep ?? 0,
        Icons.notifications,
      ),
    ];

    // Turbos row — adapt fields as needed when a dedicated turbo model exists
    final turboItems = <_PostItem>[
      _PostItem(
        S.of(context).labelShares,
        platformpost.countPostShare ?? 0,
        Icons.share,
      ),
      _PostItem(
        S.of(context).labelSaves,
        platformpost.countPostSave ?? 0,
        Icons.bookmark,
      ),
      _PostItem(
        S.of(context).labelLikes,
        platformpost.countPostLike ?? 0,
        Icons.favorite,
      ),
      _PostItem(
        S.of(context).labelCalls,
        platformpost.countPostCall ?? 0,
        Icons.phone,
      ),
      _PostItem(
        S.of(context).labelTurbos,
        platformpost.countPostBeep ?? 0,
        Icons.bolt,
      ),
      _PostItem(
        S.of(context).labelReports,
        platformpost.countPostReport ?? 0,
        Icons.flag,
      ),
      _PostItem(
        S.of(context).labelViews,
        platformpost.countPostView ?? 0,
        Icons.visibility,
      ),
      _PostItem(
        S.of(context).labelSends,
        platformpost.countPostWhatsApp ?? 0,
        Icons.send,
      ),
      _PostItem(
        S.of(context).labelBeeps,
        platformpost.countPostBeep ?? 0,
        Icons.notifications,
      ),
    ];

    return Column(
      children: [
        _buildGrid(context, title: S.of(context).labelPosts, items: postItems),
        const SizedBox(height: 5),
        _buildGrid(
          context,
          title: S.of(context).labelTurbos,
          items: turboItems,
        ),
      ],
    );
  }

  Widget _buildGrid(
    BuildContext context, {
    required String title,
    required List<_PostItem> items,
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
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge!.color,
              ),
            ),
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
              itemCount: items.length,
              itemBuilder: (context, index) => _PostPill(item: items[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostItem {
  final String label;
  final int value;
  final IconData icon;
  const _PostItem(this.label, this.value, this.icon);
}

class _PostPill extends StatefulWidget {
  final _PostItem item;
  const _PostPill({required this.item});

  @override
  State<_PostPill> createState() => _PostPillState();
}

class _PostPillState extends State<_PostPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _scaleAnim = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.item.icon, size: 18, color: Colors.black),
              const SizedBox(height: 4),
              Text(
                '${widget.item.value}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 9.sp,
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
