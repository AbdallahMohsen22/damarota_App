import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../core/theming/colors.dart';
import '../home/screens/home_screen.dart';

class SteeringBottomBar extends StatefulWidget {
  final int currentIndex;
  final int listLength;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ScrollController scrollController;

  const SteeringBottomBar({
    Key? key,
    required this.currentIndex,
    required this.listLength,
    required this.onPrevious,
    required this.onNext,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<SteeringBottomBar> createState() => _SteeringBottomBarState();
}

class _SteeringBottomBarState extends State<SteeringBottomBar> {
  bool _showCenterImage = true;
  double _lastOffset = 0.0;
  Timer? _showTimer;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!widget.scrollController.hasClients) return;
    final currentOffset = widget.scrollController.offset;
    if ((currentOffset - _lastOffset).abs() < 5) return;

    if (_showCenterImage) {
      setState(() => _showCenterImage = false);
    }

    _showTimer?.cancel();
    _showTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showCenterImage = true);
    });

    _lastOffset = currentOffset;
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final canGoPrev = widget.currentIndex > 0;
    final canGoNext = widget.currentIndex < widget.listLength - 1;
    final goldColor = ColorsManager.deepGold(context);

    final String currentPost = widget.listLength == 0
        ? '0'
        : '${(widget.currentIndex + 1).clamp(1, widget.listLength)}';
    final String totalPost = '${widget.listLength}';

    final double arrowSize = (screenWidth * 0.045).clamp(14.0, 20.0);
    final double fontSize = (screenWidth * 0.028).clamp(9.0, 13.0);

    Widget _buildArrowCounter({required double maxWidth}) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canGoPrev ? widget.onPrevious : null,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: SvgPicture.asset(
                  'assets/images/svg_icons/upp.svg',
                  width: arrowSize,
                  height: arrowSize,
                  colorFilter: ColorFilter.mode(
                    canGoPrev ? Colors.white : goldColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: currentPost,
                    style: TextStyle(
                      fontFamily: 'Digital7',
                      color: goldColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  TextSpan(
                    text: ':',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: totalPost,
                    style: TextStyle(
                      fontFamily: 'Digital7',
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ]),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 2),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canGoNext ? widget.onNext : null,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: SvgPicture.asset(
                  'assets/images/svg_icons/Downs.svg',
                  width: arrowSize,
                  height: arrowSize,
                  colorFilter: ColorFilter.mode(
                    canGoNext ? Colors.white : goldColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final double imageSize = 60.0.w;

    return SizedBox(
      // height: 70.h,
      width: 60.w,
      height: 60.h,

      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _showCenterImage ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_showCenterImage,
                child: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    ),
                    child: SizedBox(
                      width: 60.w,
                      height: 60.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            'assets/images/tbmb_home.png',
                            // width: imageSize,
                            // height: imageSize,
                            width: 60.w,
                            height: 60.h,

                            fit: BoxFit.cover,
                          ),
                          // IntrinsicWidth(
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       color: Colors.black.withOpacity(0.65),
                          //       borderRadius: BorderRadius.circular(6),
                          //     ),
                          //     child: _buildArrowCounter(
                          //       maxWidth: imageSize - 16,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _showCenterImage ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: _showCenterImage,
                child: Center(
                  child: IntrinsicWidth(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: _buildArrowCounter(
                        maxWidth: screenWidth * 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
