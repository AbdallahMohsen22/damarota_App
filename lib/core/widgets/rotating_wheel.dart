import 'package:flutter/material.dart';

class RotatingWheel extends StatefulWidget {
  final double size;

  const RotatingWheel({super.key, this.size = 24});

  @override
  State<RotatingWheel> createState() => _RotatingWheelState();
}

class _RotatingWheelState extends State<RotatingWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Image.asset(
        "assets/images/wheel.png",
        width: widget.size,
        height: widget.size,
      ),
    );
  }
}