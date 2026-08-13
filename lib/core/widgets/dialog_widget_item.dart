import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DialogWidgetItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? description;
  final VoidCallback? onPressed;
  final bool? isLoading;

  const DialogWidgetItem(
      {super.key,
      required this.title,
      required this.icon,
      this.description,
      required this.onPressed,
      this.isLoading});

  @override
  State<DialogWidgetItem> createState() => _DialogWidgetItemState();
}

class _DialogWidgetItemState extends State<DialogWidgetItem> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 1,
            ),
          ),
        ),
        child: Opacity(
          opacity: widget.onPressed == null ? 0.5 : 1.0,
          child: Row(
            children: [
              widget.isLoading == true
                  ? CupertinoActivityIndicator(color: ColorsManager.mainBlue(context))
                  : Icon(
                      widget.icon,
                      color: widget.onPressed == null
                          ? Colors.grey
                          : ColorsManager.mainBlue(context),
                      size: 25,
                    ),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyles.font15DarkBlueMedium(context).copyWith(
                        color: widget.onPressed == null ? Colors.grey : null,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      widget.description ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.font14GrayRegular(context).copyWith(
                        color: widget.onPressed == null ? Colors.grey : null,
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
