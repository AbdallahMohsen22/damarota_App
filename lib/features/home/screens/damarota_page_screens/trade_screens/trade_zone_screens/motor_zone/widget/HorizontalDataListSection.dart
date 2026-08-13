import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class HorizontalDataListSection extends StatelessWidget {
  final String seeAllText;
  final VoidCallback onSeeAllPressed;
  final Widget content;

  const HorizontalDataListSection({
    Key? key,
    required this.seeAllText,
    required this.onSeeAllPressed,
    required this.content,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // زر "See All"
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 8.h),
          child: RotatedBox(
            quarterTurns: 3,
            child: Row(
              children: [
                const Spacer(),
                InkWell(
                  onTap: onSeeAllPressed,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 4,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(
                      seeAllText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        shadows: [
                          Shadow(
                            blurRadius: 4.0,
                            color: Colors.blue.withOpacity(0.4),
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),

        // القائمة الأفقية
        Expanded(child: content),
      ],
    );
  }
}