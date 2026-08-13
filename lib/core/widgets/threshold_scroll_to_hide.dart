import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Facebook-style header: hides on scroll down, shows on scroll up.
/// One scroll gesture hides the header while content scrolls simultaneously.
class ThresholdScrollToHide extends StatefulWidget {
  final ScrollController scrollController;
  final Widget child;
  final double height;
  final Duration duration;

  const ThresholdScrollToHide({
    super.key,
    required this.scrollController,
    required this.child,
    required this.height,
    this.duration = const Duration(milliseconds: 150),
    double threshold = 100,
  });

  @override
  State<ThresholdScrollToHide> createState() => _ThresholdScrollToHideState();
}

class _ThresholdScrollToHideState extends State<ThresholdScrollToHide>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  bool _isHidden = false;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
    _heightFactor = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients || _isAnimating) return;
    final direction = widget.scrollController.position.userScrollDirection;

    if (direction == ScrollDirection.reverse && !_isHidden) {
      _isHidden = true;
      _isAnimating = true;
      _controller.reverse().then((_) => _isAnimating = false);
    } else if (direction == ScrollDirection.forward && _isHidden) {
      _isHidden = false;
      _isAnimating = true;
      _controller.forward().then((_) => _isAnimating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _heightFactor,
      builder: (context, child) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: _heightFactor.value,
          child: child,
        ),
      ),
      child: SizedBox(height: widget.height, child: widget.child),
    );
  }
}
