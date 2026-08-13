import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theming/font_weight_helper.dart';

class Keys extends StatelessWidget {
  const Keys({
    super.key,
    required this.title,
    required this.value,
    this.titleStyle,
    this.valueStyle,
  });

  final String title;
  final String value;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark ? Colors.white : Colors.black;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        AutoSizeText(
          title,
          style: titleStyle ??
              TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeightHelper.bold,
                color: defaultColor,
              ),
          maxLines: 1,
          minFontSize: 6,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
        AutoSizeText(
          value,
          style: valueStyle ??
              TextStyle(
                fontSize: 8,
                fontWeight: FontWeightHelper.bold,
                color: defaultColor,
              ),
          maxLines: 1,
          minFontSize: 6,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// class Keys extends StatelessWidget {
//   Keys({super.key, required this.title, required this.value});
//   String title;
//   String value;
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         AutoSizeText(
//           title,
//           style: const TextStyle(
//             fontSize: 13.5,
//             fontWeight: FontWeightHelper.bold,
//             color: Colors.black,
//           ),
//           maxLines: 1,
//         ),
//         AutoSizeText(
//           value,
//           style: const TextStyle(
//             fontSize: 8,
//             fontWeight: FontWeightHelper.bold,
//             color: Colors.black,
//           ),
//           maxLines: 1,
//         ),
//       ],
//     );
//   }
// }
