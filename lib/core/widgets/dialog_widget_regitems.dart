import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DialogWidgetRegitems extends StatefulWidget {
  final String title;
  final String? description;
  final VoidCallback? onPressed;
  final bool? isLoading;
  final Widget? icon;
  final double? size;
  final Color? titleColor;
  final bool? hideBorder;
  const DialogWidgetRegitems({
    super.key,
    required this.title,
    this.description,
    required this.onPressed,
    this.isLoading,
    this.size = 25,
    this.icon,
    this.hideBorder = false,
    this.titleColor,
  });

  @override
  State<DialogWidgetRegitems> createState() => _DialogWidgetItemState();
}

class _DialogWidgetItemState extends State<DialogWidgetRegitems> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            bottom: widget.hideBorder == true
                ? BorderSide.none
                : BorderSide(
                    color: ColorsManager.deepGold(context).withOpacity(0.2),
                    width: 1,
                  ),
          ),
        ),
        child: Opacity(
          opacity: widget.onPressed == null ? 0.5 : 1.0,
          child: Row(
            children: [
              widget.isLoading == true
                  ? CupertinoActivityIndicator(
                      color: ColorsManager.deepGold(context),
                    )
                  : SizedBox(
                      child: widget.icon,
                      width: widget.size!,
                      height: widget.size!,
                    ),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyles.font15GoldRegular(context).copyWith(
                        color: widget.titleColor != null
                            ? widget.titleColor
                            : widget.onPressed == null
                            ? ColorsManager.deepGold(context)
                            : null,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      widget.description ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.font14GrayRegular(context).copyWith(
                        color: widget.onPressed == null
                            ? ColorsManager.deepGold(context)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
