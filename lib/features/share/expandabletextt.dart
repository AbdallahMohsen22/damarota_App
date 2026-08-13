import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ExpandableText extends StatefulWidget {
  final String text;

  const ExpandableText({super.key, required this.text});

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;
  bool _needsExpansion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkIfNeedsExpansion();
      }
    });
  }

  void _checkIfNeedsExpansion() {
    if (!mounted) return;

    final double maxVisibleWidth = MediaQuery.of(context).size.width / 2;
    final textPainter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout(maxWidth: maxVisibleWidth);
    if (textPainter.didExceedMaxLines) {
      if (mounted) {
        setState(() {
          _needsExpansion = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxVisibleWidth = MediaQuery.of(context).size.width / 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          constraints: BoxConstraints(
            maxWidth: _expanded ? double.infinity : maxVisibleWidth,
          ),
          child: _needsExpansion
              ? RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    children: [
                      TextSpan(
                        text: _expanded
                            ? widget.text
                            : _getTrimmedText(widget.text, maxVisibleWidth),
                      ),
                      TextSpan(
                        text: _expanded ? ' See less' : ' See more...',
                        style: TextStyle(
                          foreground: ColorsManager.deepGoldPaint(context),
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            setState(() {
                              _expanded = !_expanded;
                            });
                          },
                      ),
                    ],
                  ),
                )
              : Text(
                  widget.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
        );
      },
    );
  }

  String _getTrimmedText(String text, double maxWidth) {
    final textStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );

    String result = text;
    for (int i = text.length; i > 0; i--) {
      final testText = text.substring(0, i) + '... See more...';
      textPainter.text = TextSpan(text: testText, style: textStyle);
      textPainter.layout(maxWidth: maxWidth);

      if (!textPainter.didExceedMaxLines) {
        result = text.substring(0, i) + '...';
        break;
      }
    }

    return result;
  }
}





// import 'package:flutter/material.dart';
//
// class ExpandableText extends StatefulWidget {
//   final String text;
//
//   const ExpandableText({super.key, required this.text});
//
//   @override
//   State<ExpandableText> createState() => _ExpandableTextState();
// }
//
// class _ExpandableTextState extends State<ExpandableText> {
//   bool _expanded = false;
//   bool _needsExpansion = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkIfNeedsExpansion();
//     });
//   }
//
//   void _checkIfNeedsExpansion() async {
//     final double maxVisibleWidth = MediaQuery.of(context).size.width / 2;
//
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: widget.text,
//         style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
//       ),
//       maxLines: 1,
//       textDirection: TextDirection.ltr,
//     );
//
//     textPainter.layout(maxWidth: maxVisibleWidth);
//
//     if (textPainter.didExceedMaxLines) {
//       setState(() {
//         _needsExpansion = true;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final double maxVisibleWidth = MediaQuery.of(context).size.width / 2;
//
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               constraints: BoxConstraints(
//                 maxWidth: _expanded ? double.infinity : maxVisibleWidth,
//               ),
//               padding: const EdgeInsets.symmetric(vertical: 4),
//               child: Text(
//                 widget.text,
//                 maxLines: _expanded ? null : 1,
//                 overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
//                 style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//               ),
//             ),
//             // فقط إذا النص طويل
//             if (_needsExpansion)
//               GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     _expanded = !_expanded;
//                   });
//                 },
//                 child: Text(
//                   _expanded ? "See less" : "See more...",
//                   style: const TextStyle(color: Colors.blue, fontSize: 14),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
// }