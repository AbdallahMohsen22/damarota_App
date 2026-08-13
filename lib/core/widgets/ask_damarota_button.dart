import 'package:flutter/material.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../theming/colors.dart';
import 'ask_damarota_qr_dialog.dart';

class AskDamarotaButton extends StatefulWidget {
  final String phoneNumber;
  final String title;
  final double height;
  final double wheelSize;
  final double spacing;

  const AskDamarotaButton({
    super.key,
    required this.phoneNumber,
    this.title = 'damarota',
    this.height = 40,
    this.wheelSize = 35,
    this.spacing = 6,
  });

  @override
  State<AskDamarotaButton> createState() => _AskDamarotaButtonState();
}

class _AskDamarotaButtonState extends State<AskDamarotaButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          showAskDamarotaQrDialog(
            context,
            phoneNumber: widget.phoneNumber,
            title: widget.title,
          );
        },
        child: SizedBox(
          height: widget.height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _controller,
                child: Image.asset(
                  'assets/images/wheel.png',
                  width: widget.wheelSize,
                  height: widget.wheelSize,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: widget.spacing),
              Flexible(
                child: Text(
                  S.of(context).askDamarota,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.font14BlackBold(context).copyWith(
                    // color: Colors.black,
                    color: ColorsManager.primaryText(context),
                    fontSize: 13,
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
